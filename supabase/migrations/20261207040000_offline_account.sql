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
