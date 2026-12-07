-- Al-Qadhiya — schéma initial (phase 1)
-- Toutes les tables ont la Row Level Security : un membre ne voit que les
-- données de son foyer. Les changements de foyer (créer, rejoindre) passeront
-- par des fonctions RPC en phase 2, jamais par une écriture directe.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.households (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(name) between 1 and 80),
  created_at  timestamptz not null default now()
);

create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  display_name  text check (char_length(display_name) <= 80),
  household_id  uuid references public.households (id) on delete set null,
  push_token    text,
  created_at    timestamptz not null default now()
);
create index profiles_household_id_idx on public.profiles (household_id);

create table public.invitations (
  id            uuid primary key default gen_random_uuid(),
  household_id  uuid not null references public.households (id) on delete cascade,
  code          text not null unique,
  expires_at    timestamptz not null default now() + interval '7 days',
  accepted_by   uuid references public.profiles (id) on delete set null
);
create index invitations_household_id_idx on public.invitations (household_id);

create table public.shopping_lists (
  id            uuid primary key default gen_random_uuid(),
  household_id  uuid not null references public.households (id) on delete cascade,
  title         text not null check (char_length(title) between 1 and 120),
  status        text not null default 'draft'
                  check (status in ('draft', 'sent', 'shopping', 'done')),
  created_by    uuid references public.profiles (id) on delete set null,
  shopper_id    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index shopping_lists_household_id_idx on public.shopping_lists (household_id);

create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  slug        text not null unique,
  name_ar     text not null,
  sort_order  int  not null default 0
);

-- Catalogue partagé (données publiques Open Food Facts / web), écrit
-- uniquement par les Edge Functions (service role).
create table public.products (
  id          uuid primary key default gen_random_uuid(),
  barcode     text unique,
  brand       text,
  name        text not null,
  variant     text,
  size_value  numeric check (size_value is null or size_value > 0),
  size_unit   text,
  image_url   text,
  source      text not null check (source in ('off', 'web', 'photo', 'manual')),
  source_url  text,
  raw         jsonb,
  updated_at  timestamptz not null default now()
);

create table public.list_items (
  id                 uuid primary key default gen_random_uuid(),
  list_id            uuid not null references public.shopping_lists (id) on delete cascade,
  product_id         uuid references public.products (id) on delete set null,
  label              text not null check (char_length(label) between 1 and 200),
  category_id        uuid references public.categories (id) on delete set null,
  quantity           numeric not null default 1 check (quantity > 0),
  unit               text not null default 'piece'
                       check (unit in ('kg', 'g', 'piece', 'l', 'pack')),
  criteria           text,
  note               text,
  photo_url          text,
  max_price          numeric check (max_price is null or max_price >= 0),
  substitution_rule  text not null default 'none'
                       check (substitution_rule in ('none', 'same_brand', 'shopper_choice')),
  status             text not null default 'pending'
                       check (status in ('pending', 'found', 'substituted', 'missing')),
  position           int not null default 0,
  created_by         uuid references public.profiles (id) on delete set null,
  updated_at         timestamptz not null default now()
);
create index list_items_list_id_idx on public.list_items (list_id);

create table public.scans (
  id          uuid primary key default gen_random_uuid(),
  item_id     uuid not null references public.list_items (id) on delete cascade,
  barcode     text not null,
  verdict     text not null check (verdict in ('match', 'close', 'different')),
  scanned_by  uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now()
);
create index scans_item_id_idx on public.scans (item_id);

create table public.substitutions (
  id                   uuid primary key default gen_random_uuid(),
  item_id              uuid not null references public.list_items (id) on delete cascade,
  proposed_product_id  uuid references public.products (id) on delete set null,
  proposed_label       text,
  photo_url            text,
  status               text not null default 'pending'
                         check (status in ('pending', 'accepted', 'refused', 'auto_applied')),
  created_at           timestamptz not null default now(),
  decided_at           timestamptz
);
create index substitutions_item_id_idx on public.substitutions (item_id);

create table public.item_messages (
  id          uuid primary key default gen_random_uuid(),
  item_id     uuid not null references public.list_items (id) on delete cascade,
  author_id   uuid references public.profiles (id) on delete set null,
  body        text not null check (char_length(body) between 1 and 1000),
  created_at  timestamptz not null default now()
);
create index item_messages_item_id_idx on public.item_messages (item_id);

-- ---------------------------------------------------------------------------
-- updated_at automatique
-- ---------------------------------------------------------------------------

create function public.touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

create trigger shopping_lists_touch before update on public.shopping_lists
  for each row execute function public.touch_updated_at();
create trigger list_items_touch before update on public.list_items
  for each row execute function public.touch_updated_at();
create trigger products_touch before update on public.products
  for each row execute function public.touch_updated_at();

-- ---------------------------------------------------------------------------
-- Profil créé à l'inscription
-- ---------------------------------------------------------------------------

create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name',
                           split_part(new.email, '@', 1)));
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Fonctions d'accès (security definer pour éviter la récursion RLS)
-- ---------------------------------------------------------------------------

create function public.my_household_id() returns uuid
language sql stable security definer set search_path = '' as $$
  select household_id from public.profiles where id = auth.uid()
$$;

create function public.can_access_list(p_list_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.shopping_lists l
    where l.id = p_list_id
      and l.household_id = public.my_household_id()
  )
$$;

create function public.can_access_item(p_item_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.list_items i
    join public.shopping_lists l on l.id = i.list_id
    where i.id = p_item_id
      and l.household_id = public.my_household_id()
  )
$$;

revoke execute on function public.my_household_id() from public, anon;
revoke execute on function public.can_access_list(uuid) from public, anon;
revoke execute on function public.can_access_item(uuid) from public, anon;
grant execute on function public.my_household_id() to authenticated;
grant execute on function public.can_access_list(uuid) to authenticated;
grant execute on function public.can_access_item(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------

alter table public.households     enable row level security;
alter table public.profiles       enable row level security;
alter table public.invitations    enable row level security;
alter table public.shopping_lists enable row level security;
alter table public.categories     enable row level security;
alter table public.products       enable row level security;
alter table public.list_items     enable row level security;
alter table public.scans          enable row level security;
alter table public.substitutions  enable row level security;
alter table public.item_messages  enable row level security;

-- Foyer : lecture et renommage par ses membres. Création via RPC (phase 2).
create policy households_select on public.households for select to authenticated
  using (id = public.my_household_id());
create policy households_update on public.households for update to authenticated
  using (id = public.my_household_id()) with check (id = public.my_household_id());

-- Profils : soi-même et les membres de son foyer.
create policy profiles_select on public.profiles for select to authenticated
  using (id = auth.uid() or household_id = public.my_household_id());
create policy profiles_update on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
-- household_id ne se change que par RPC.
revoke update on public.profiles from authenticated;
grant update (display_name, push_token) on public.profiles to authenticated;

-- Invitations : gérées par les membres du foyer ; acceptation via RPC.
create policy invitations_select on public.invitations for select to authenticated
  using (household_id = public.my_household_id());
create policy invitations_insert on public.invitations for insert to authenticated
  with check (household_id = public.my_household_id());
create policy invitations_delete on public.invitations for delete to authenticated
  using (household_id = public.my_household_id());

-- Listes : tout le foyer.
create policy shopping_lists_all on public.shopping_lists for all to authenticated
  using (household_id = public.my_household_id())
  with check (household_id = public.my_household_id());

-- Catégories et catalogue produits : lecture seule pour les utilisateurs.
create policy categories_select on public.categories for select to authenticated
  using (true);
create policy products_select on public.products for select to authenticated
  using (true);

-- Articles et tables rattachées : via la liste du foyer.
create policy list_items_all on public.list_items for all to authenticated
  using (public.can_access_list(list_id))
  with check (public.can_access_list(list_id));

create policy scans_all on public.scans for all to authenticated
  using (public.can_access_item(item_id))
  with check (public.can_access_item(item_id));

create policy substitutions_all on public.substitutions for all to authenticated
  using (public.can_access_item(item_id))
  with check (public.can_access_item(item_id));

create policy item_messages_select on public.item_messages for select to authenticated
  using (public.can_access_item(item_id));
create policy item_messages_insert on public.item_messages for insert to authenticated
  with check (public.can_access_item(item_id) and author_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Temps réel
-- ---------------------------------------------------------------------------

alter publication supabase_realtime add table
  public.shopping_lists, public.list_items, public.substitutions, public.item_messages;

-- ---------------------------------------------------------------------------
-- Catégories de départ (à compléter)
-- ---------------------------------------------------------------------------

insert into public.categories (slug, name_ar, sort_order) values
  ('fruits',    'غلة',  10),
  ('legumes',   'خضرة', 20),
  ('boucherie', 'جزار', 30);
