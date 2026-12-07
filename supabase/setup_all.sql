-- Al-Qadhiya : installation complète de la base, à coller en une fois dans
-- Supabase → SQL Editor → New query → Run.
-- Fichier généré : concaténation, dans l'ordre, de supabase/migrations/*.sql.
-- Ne l'exécuter qu'une seule fois, sur un projet vide.

-- Planificateur des remplacements (F09) : activé ici s'il est disponible.
do $$ begin
  create extension if not exists pg_cron;
exception when others then
  raise notice 'pg_cron indisponible : activer Database → Extensions → pg_cron';
end $$;


-- ======== 20261207000000_initial_schema.sql ========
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

-- ======== 20261207010000_households_and_items.sql ========
-- Al-Qadhiya — phase 2 : foyer, invitations, fiche article, catégories, photos.

-- ---------------------------------------------------------------------------
-- Foyer : création et invitations (F01)
-- ---------------------------------------------------------------------------

-- Crée un foyer et y rattache l'appelant. Refuse s'il a déjà un foyer.
create function public.create_household(p_name text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_id uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if public.my_household_id() is not null then
    raise exception 'already_in_household' using errcode = 'P0001';
  end if;
  insert into public.households (name) values (trim(p_name)) returning id into v_id;
  update public.profiles set household_id = v_id where id = auth.uid();
  return v_id;
end $$;

-- Génère un code d'invitation de 8 caractères (sans 0/O/1/I), valable 7 jours.
create function public.create_invitation() returns table (code text, expires_at timestamptz)
language plpgsql security definer set search_path = '' as $$
declare
  v_household uuid := public.my_household_id();
  v_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_code text;
begin
  if v_household is null then
    raise exception 'no_household' using errcode = 'P0001';
  end if;
  loop
    select string_agg(substr(v_alphabet, 1 + (get_byte(b, i) % 32), 1), '')
      into v_code
      from (select extensions.gen_random_bytes(8) as b) r, generate_series(0, 7) i;
    exit when not exists (select 1 from public.invitations i where i.code = v_code);
  end loop;
  return query
    insert into public.invitations (household_id, code)
    values (v_household, v_code)
    returning invitations.code, invitations.expires_at;
end $$;

-- Rejoint le foyer de l'invitation. L'appelant ne doit pas avoir de foyer.
create function public.accept_invitation(p_code text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_inv public.invitations;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if public.my_household_id() is not null then
    raise exception 'already_in_household' using errcode = 'P0001';
  end if;
  select * into v_inv from public.invitations
    where code = upper(trim(p_code)) for update;
  if not found then
    raise exception 'invitation_not_found' using errcode = 'P0001';
  end if;
  if v_inv.accepted_by is not null then
    raise exception 'invitation_used' using errcode = 'P0001';
  end if;
  if v_inv.expires_at < now() then
    raise exception 'invitation_expired' using errcode = 'P0001';
  end if;
  update public.invitations set accepted_by = auth.uid() where id = v_inv.id;
  update public.profiles set household_id = v_inv.household_id where id = auth.uid();
  return v_inv.household_id;
end $$;

revoke execute on function public.create_household(text) from public, anon;
revoke execute on function public.create_invitation() from public, anon;
revoke execute on function public.accept_invitation(text) from public, anon;
grant execute on function public.create_household(text) to authenticated;
grant execute on function public.create_invitation() to authenticated;
grant execute on function public.accept_invitation(text) to authenticated;

-- Les invitations se créent uniquement via create_invitation().
drop policy invitations_insert on public.invitations;

-- ---------------------------------------------------------------------------
-- Produits saisis à la main (F03) : privés au foyer.
-- household_id null = catalogue partagé (Open Food Facts, web), écrit par les
-- Edge Functions ; household_id renseigné = produit manuel de ce foyer.
-- ---------------------------------------------------------------------------

alter table public.products
  add column household_id uuid references public.households (id) on delete cascade;
create index products_household_id_idx on public.products (household_id);

drop policy products_select on public.products;
create policy products_select on public.products for select to authenticated
  using (household_id is null or household_id = public.my_household_id());
create policy products_insert_manual on public.products for insert to authenticated
  with check (source = 'manual' and household_id = public.my_household_id());
create policy products_update_manual on public.products for update to authenticated
  using (source = 'manual' and household_id = public.my_household_id())
  with check (source = 'manual' and household_id = public.my_household_id());

-- ---------------------------------------------------------------------------
-- Catégories (F17) : liste de départ, à relire. « other » sert par défaut.
-- ---------------------------------------------------------------------------

insert into public.categories (slug, name_ar, sort_order) values
  ('poissonnerie', 'حوت',              40),
  ('cremerie',     'حليب و مشتقاتو',   50),
  ('boulangerie',  'خبز و مرطبات',     60),
  ('epicerie',     'عطرية',            70),
  ('boissons',     'مشروبات',          80),
  ('surgeles',     'مجمّد',            90),
  ('hygiene',      'نظافة و تنظيف',   100),
  ('bebe',         'صغار',            110),
  ('other',        'حاجات أخرى',      999)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------------
-- Photos des articles : bucket privé, un dossier par foyer.
-- Chemin : <household_id>/<uuid>.jpg
-- ---------------------------------------------------------------------------

insert into storage.buckets (id, name, public)
values ('item-photos', 'item-photos', false)
on conflict (id) do nothing;

create policy item_photos_select on storage.objects for select to authenticated
  using (bucket_id = 'item-photos'
         and (storage.foldername(name))[1] = public.my_household_id()::text);
create policy item_photos_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'item-photos'
              and (storage.foldername(name))[1] = public.my_household_id()::text);
create policy item_photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'item-photos'
         and (storage.foldername(name))[1] = public.my_household_id()::text);

-- ======== 20261207020000_lookup_product.sql ========
-- Phase 3 : produits trouvés par lookup-product.
-- Le catalogue partagé (household_id null) ne reçoit que les fiches Open Food Facts
-- écrites par la fonction serveur. Une proposition web ou photo validée par un foyer
-- reste privée à ce foyer, même si elle porte un code-barres.

alter table public.products drop constraint if exists products_barcode_key;
create unique index if not exists products_barcode_catalog_key
  on public.products (barcode) where household_id is null and barcode is not null;
create unique index if not exists products_barcode_household_key
  on public.products (household_id, barcode) where household_id is not null and barcode is not null;

-- ======== 20261207030000_substitutions_notifications.sql ========
-- Al-Qadhiya — phase 6 : remplacements (F08, F09) et notifications (F10).

-- ---------------------------------------------------------------------------
-- Délai de réponse à un remplacement : réglage du foyer (2, 5, 10 ou 15 min).
-- ---------------------------------------------------------------------------

alter table public.households
  add column substitution_delay_minutes int not null default 5
    check (substitution_delay_minutes in (2, 5, 10, 15));

-- Seul ce réglage est modifiable par les membres (le nom l'était déjà).
revoke update on public.households from authenticated;
grant update (name, substitution_delay_minutes) on public.households to authenticated;

-- ---------------------------------------------------------------------------
-- Remplacements
-- ---------------------------------------------------------------------------

alter table public.substitutions
  add column list_id        uuid references public.shopping_lists (id) on delete cascade,
  add column proposed_by    uuid references public.profiles (id) on delete set null,
  add column proposed_brand text,
  add column expires_at     timestamptz;

-- Une seule proposition en attente par article.
create unique index substitutions_one_pending_idx on public.substitutions (item_id)
  where status = 'pending';
-- list_id : copie de celle de l'article, pour suivre une liste en temps réel.
create index substitutions_list_id_idx on public.substitutions (list_id);
create index substitutions_expiry_idx on public.substitutions (expires_at)
  where status = 'pending';

-- À l'insertion : auteur, statut et échéance fixés par le serveur, quel que
-- soit ce qu'envoie l'application.
create function public.substitution_defaults() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_delay int;
begin
  select h.substitution_delay_minutes, i.list_id into v_delay, new.list_id
    from public.list_items i
    join public.shopping_lists l on l.id = i.list_id
    join public.households h on h.id = l.household_id
    where i.id = new.item_id;
  new.proposed_by := auth.uid();
  new.status := 'pending';
  new.created_at := now();
  new.decided_at := null;
  new.expires_at := now() + make_interval(mins => coalesce(v_delay, 5));
  if new.proposed_brand is null and new.proposed_product_id is not null then
    select p.brand into new.proposed_brand from public.products p where p.id = new.proposed_product_id;
  end if;
  return new;
end $$;

create trigger substitutions_defaults before insert on public.substitutions
  for each row execute function public.substitution_defaults();

-- Les décisions passent par decide_substitution() ou par la règle automatique :
-- l'application ne modifie ni ne supprime une proposition directement.
drop policy substitutions_all on public.substitutions;
create policy substitutions_select on public.substitutions for select to authenticated
  using (public.can_access_item(item_id));
create policy substitutions_insert on public.substitutions for insert to authenticated
  with check (public.can_access_item(item_id));
revoke update, delete on public.substitutions from authenticated;

-- Décision du demandeur, en un geste (F08).
-- Acceptée : l'article est « remplacé ». Refusée : l'article redevient à chercher.
create function public.decide_substitution(p_id uuid, p_accept boolean) returns text
language plpgsql security definer set search_path = '' as $$
declare
  v_sub public.substitutions;
begin
  select * into v_sub from public.substitutions where id = p_id for update;
  if not found or not public.can_access_item(v_sub.item_id) then
    raise exception 'substitution_not_found' using errcode = 'P0001';
  end if;
  if v_sub.status <> 'pending' then
    raise exception 'substitution_already_decided' using errcode = 'P0001';
  end if;
  update public.substitutions
    set status = case when p_accept then 'accepted' else 'refused' end, decided_at = now()
    where id = p_id;
  update public.list_items
    set status = case when p_accept then 'substituted' else 'pending' end
    where id = v_sub.item_id;
  return case when p_accept then 'accepted' else 'refused' end;
end $$;

revoke execute on function public.decide_substitution(uuid, boolean) from public, anon;
grant execute on function public.decide_substitution(uuid, boolean) to authenticated;

-- Règle de remplacement à l'échéance (F09) :
--   none           → refusée, l'article est marqué manquant ;
--   same_brand     → acceptée si même marque, sinon refusée et manquant ;
--   shopper_choice → acceptée (« كيف ما تشوف »).
create function public.apply_expired_substitutions() returns int
language plpgsql security definer set search_path = '' as $$
declare
  r record;
  v_ok boolean;
  v_count int := 0;
begin
  for r in
    select s.id, s.item_id, s.proposed_brand, i.substitution_rule, p.brand as item_brand
      from public.substitutions s
      join public.list_items i on i.id = s.item_id
      left join public.products p on p.id = i.product_id
      where s.status = 'pending' and s.expires_at <= now()
      for update of s skip locked
  loop
    v_ok := case r.substitution_rule
      when 'shopper_choice' then true
      when 'same_brand' then coalesce(
        lower(trim(r.proposed_brand)) <> '' and lower(trim(r.proposed_brand)) = lower(trim(r.item_brand)), false)
      else false
    end;
    update public.substitutions
      set status = case when v_ok then 'auto_applied' else 'refused' end, decided_at = now()
      where id = r.id;
    update public.list_items
      set status = case when v_ok then 'substituted' else 'missing' end
      where id = r.item_id;
    v_count := v_count + 1;
  end loop;
  return v_count;
end $$;

revoke execute on function public.apply_expired_substitutions() from public, anon, authenticated;

-- Toutes les minutes, côté serveur (téléphones éteints compris).
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule('apply-substitution-rules', '* * * * *',
                          'select public.apply_expired_substitutions()');
  else
    raise notice 'pg_cron absent : planifier apply_expired_substitutions() à la main';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- Notifications (F10) : chaque événement est écrit dans notification_events ;
-- un Database Webhook (INSERT) appelle l'Edge Function `notify`, qui relit
-- l'événement avec la clé de service et l'envoie par Firebase Cloud Messaging.
-- ---------------------------------------------------------------------------

create table public.notification_events (
  id               uuid primary key default gen_random_uuid(),
  household_id     uuid not null references public.households (id) on delete cascade,
  kind             text not null check (kind in ('list_sent', 'shopping_started',
                                                 'substitution_requested', 'shopping_done')),
  list_id          uuid references public.shopping_lists (id) on delete cascade,
  item_id          uuid references public.list_items (id) on delete cascade,
  substitution_id  uuid references public.substitutions (id) on delete cascade,
  actor_id         uuid references public.profiles (id) on delete set null,
  recipients       uuid[] not null,
  created_at       timestamptz not null default now(),
  sent_at          timestamptz
);
create index notification_events_unsent_idx on public.notification_events (created_at)
  where sent_at is null;

-- Réservée au serveur : aucune politique pour les utilisateurs.
alter table public.notification_events enable row level security;
revoke all on public.notification_events from authenticated, anon;

-- Autres membres du foyer que l'auteur de l'action.
create function public.household_members_except(p_household uuid, p_actor uuid) returns uuid[]
language sql stable security definer set search_path = '' as $$
  select coalesce(array_agg(p.id order by p.created_at), '{}')
    from public.profiles p
    where p.household_id = p_household and p.id is distinct from p_actor
$$;
revoke execute on function public.household_members_except(uuid, uuid) from public, anon, authenticated;

create function public.notify_list_status() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_kind text;
  v_actor uuid := coalesce(auth.uid(), new.shopper_id);
  v_to uuid[];
begin
  if new.status is not distinct from old.status then
    return new;
  end if;
  v_kind := case new.status
    when 'sent' then 'list_sent'
    when 'shopping' then 'shopping_started'
    when 'done' then 'shopping_done'
  end;
  if v_kind is null then
    return new;
  end if;
  v_to := public.household_members_except(new.household_id, v_actor);
  if cardinality(v_to) > 0 then
    insert into public.notification_events (household_id, kind, list_id, actor_id, recipients)
      values (new.household_id, v_kind, new.id, v_actor, v_to);
  end if;
  return new;
end $$;

create trigger shopping_lists_notify after update of status on public.shopping_lists
  for each row execute function public.notify_list_status();

-- Remplacement demandé : à la personne qui a créé l'article ; si c'est
-- l'acheteur lui-même (ou personne), aux autres membres du foyer.
create function public.notify_substitution() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_item public.list_items;
  v_household uuid;
  v_to uuid[];
begin
  select * into v_item from public.list_items where id = new.item_id;
  select household_id into v_household from public.shopping_lists where id = v_item.list_id;
  if v_item.created_by is not null and v_item.created_by is distinct from new.proposed_by then
    v_to := array[v_item.created_by];
  else
    v_to := public.household_members_except(v_household, new.proposed_by);
  end if;
  if cardinality(v_to) > 0 then
    insert into public.notification_events
      (household_id, kind, list_id, item_id, substitution_id, actor_id, recipients)
      values (v_household, 'substitution_requested', v_item.list_id, v_item.id, new.id,
              new.proposed_by, v_to);
  end if;
  return new;
end $$;

create trigger substitutions_notify after insert on public.substitutions
  for each row execute function public.notify_substitution();

-- ======== 20261207040000_offline_account.sql ========
-- Al-Qadhiya — phase 7 : modifications hors-ligne, export et suppression du compte.

-- ---------------------------------------------------------------------------
-- Hors-ligne : « la dernière modification gagne », article par article.
-- changed_at = moment où la modification a été faite sur le téléphone (même
-- envoyée plus tard). Une modification plus ancienne que celle déjà en base
-- est ignorée : un article trouvé ou remplacé en rayon n'est donc jamais remis
-- « à chercher » par une modification faite avant, mais envoyée en retard.
-- ---------------------------------------------------------------------------

alter table public.list_items add column changed_at timestamptz;

create function public.list_items_keep_latest() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.changed_at is not null and old.changed_at is not null
     and new.changed_at < old.changed_at then
    return null; -- modification périmée : la ligne reste telle quelle
  end if;
  -- Les changements faits par le serveur (remplacements) comptent maintenant.
  if new.changed_at is null or new.changed_at is not distinct from old.changed_at then
    new.changed_at := now();
  end if;
  return new;
end $$;

create trigger list_items_keep_latest before update on public.list_items
  for each row execute function public.list_items_keep_latest();

-- ---------------------------------------------------------------------------
-- Export des données (appelé par l'Edge Function `account`, clé de service).
-- ---------------------------------------------------------------------------

create function public.export_account(p_user uuid) returns jsonb
language sql stable security definer set search_path = '' as $$
  with me as (
    select p.*, u.email from public.profiles p join auth.users u on u.id = p.id where p.id = p_user
  ),
  h as (select hh.* from public.households hh join me on me.household_id = hh.id)
  select jsonb_build_object(
    'exported_at', now(),
    'account', (select jsonb_build_object('email', email, 'display_name', display_name, 'created_at', created_at) from me),
    'household', (select jsonb_build_object(
        'name', h.name,
        'created_at', h.created_at,
        'substitution_delay_minutes', h.substitution_delay_minutes,
        'members', (select coalesce(jsonb_agg(coalesce(p.display_name, '') order by p.created_at), '[]')
                      from public.profiles p where p.household_id = h.id)
      ) from h),
    'lists', (select coalesce(jsonb_agg(jsonb_build_object(
        'title', l.title, 'status', l.status, 'created_at', l.created_at, 'updated_at', l.updated_at,
        'items', (select coalesce(jsonb_agg(jsonb_build_object(
            'label', i.label, 'quantity', i.quantity, 'unit', i.unit, 'criteria', i.criteria,
            'note', i.note, 'photo_url', i.photo_url, 'max_price', i.max_price,
            'substitution_rule', i.substitution_rule, 'status', i.status,
            'product', (select to_jsonb(pr) - 'raw' - 'household_id' from public.products pr where pr.id = i.product_id),
            'scans', (select coalesce(jsonb_agg(jsonb_build_object(
                'barcode', s.barcode, 'verdict', s.verdict, 'created_at', s.created_at) order by s.created_at), '[]')
                from public.scans s where s.item_id = i.id),
            'substitutions', (select coalesce(jsonb_agg(jsonb_build_object(
                'proposed_label', s.proposed_label, 'proposed_brand', s.proposed_brand, 'photo_url', s.photo_url,
                'status', s.status, 'created_at', s.created_at, 'decided_at', s.decided_at) order by s.created_at), '[]')
                from public.substitutions s where s.item_id = i.id),
            'messages', (select coalesce(jsonb_agg(jsonb_build_object(
                'body', m.body, 'created_at', m.created_at) order by m.created_at), '[]')
                from public.item_messages m where m.item_id = i.id)
          ) order by i.position, i.label), '[]') from public.list_items i where i.list_id = l.id)
      ) order by l.created_at), '[]') from public.shopping_lists l join h on h.id = l.household_id)
  )
$$;

revoke execute on function public.export_account(uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Suppression du compte. Le foyer et ses listes restent pour le conjoint ;
-- si l'utilisateur était le dernier membre, tout le foyer est supprimé.
-- Renvoie l'id du foyer supprimé (pour effacer ses photos), sinon null.
-- Le compte lui-même (auth.users, profil en cascade) est supprimé ensuite par
-- l'Edge Function `account`.
-- ---------------------------------------------------------------------------

create function public.delete_account_data(p_user uuid) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_household uuid;
begin
  select household_id into v_household from public.profiles where id = p_user for update;
  update public.profiles set push_token = null, household_id = null where id = p_user;
  if v_household is null then
    return null;
  end if;
  if exists (select 1 from public.profiles where household_id = v_household) then
    return null;
  end if;
  delete from public.households where id = v_household;
  return v_household;
end $$;

revoke execute on function public.delete_account_data(uuid) from public, anon, authenticated;

-- ======== 20261207050000_hardening.sql ========
-- Renforcement (conseils de sécurité Supabase) : les fonctions de déclencheur
-- ne sont pas appelables par l'API, et touch_updated_at a un search_path fixe.

alter function public.touch_updated_at() set search_path = '';

revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.notify_list_status() from public, anon, authenticated;
revoke execute on function public.notify_substitution() from public, anon, authenticated;
revoke execute on function public.substitution_defaults() from public, anon, authenticated;
revoke execute on function public.list_items_keep_latest() from public, anon, authenticated;
revoke execute on function public.touch_updated_at() from public, anon, authenticated;
