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
