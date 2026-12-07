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
