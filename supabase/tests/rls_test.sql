-- Scénarios RLS et RPC. Lancer avec : supabase/tests/run_local.sh
\set ON_ERROR_STOP 0
\pset tuples_only on
\pset format unaligned

insert into auth.users values
 ('11111111-1111-1111-1111-111111111111', 'a1@x.tn', '{}'),
 ('22222222-2222-2222-2222-222222222222', 'a2@x.tn', '{}'),
 ('33333333-3333-3333-3333-333333333333', 'b1@x.tn', '{"full_name":"Bilel"}');

set role authenticated;

\echo '== a1 crée le foyer A et une invitation'
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
select 'foyer créé: ' || (create_household('Dar A') is not null);
select 'deuxième foyer refusé:';
select create_household('encore');
select 'code: ' || length(code) || ' caractères' from create_invitation();
select code from invitations limit 1 \gset

\echo '== a2 rejoint avec le code (en minuscules)'
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
select 'a2 rejoint: ' || (accept_invitation(lower(:'code')) is not null);
select 'membres vus par a2: ' || count(*) from profiles;

\echo '== b1 tente de réutiliser le code'
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
select accept_invitation(:'code');
select 'code inconnu:';
select accept_invitation('ZZZZZZZZ');
select 'b1 voit les invitations de A: ' || count(*) from invitations;
select 'b1 insère une invitation directement:';
insert into invitations (household_id, code) values ((select id from households limit 1), 'HACK');

\echo '== b1 crée son foyer B'
select create_household('Dar B') as foyer_b \gset
select 'foyer B créé';

\echo '== a1 crée une liste, un produit manuel, un article'
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
insert into shopping_lists (household_id, title) values (my_household_id(), 'Samedi');
insert into products (household_id, name, brand, source) values (my_household_id(), 'ماء', 'Safia', 'manual');
insert into list_items (list_id, label, product_id, category_id)
  select l.id, 'ماء', p.id, c.id from shopping_lists l, products p, categories c where c.slug = 'boissons';
select 'a1 voit produits: ' || count(*) from products;
select 'produit manuel pour le foyer B refusé:';
insert into products (household_id, name, source) values (:'foyer_b', 'x', 'manual');

\echo '== b1 ne voit rien de A'
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
select 'b1 listes: ' || count(*) || ', produits: ' || (select count(*) from products) || ', articles: ' || (select count(*) from list_items) from shopping_lists;
select 'catégories: ' || count(*) from categories;

\echo '== photos'
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
insert into storage.objects (bucket_id, name) values ('item-photos', my_household_id()::text || '/p.jpg');
select 'a1 dépose dans son dossier: ok';
select 'a1 dépose dans un autre dossier:';
insert into storage.objects (bucket_id, name) values ('item-photos', :'foyer_b' || '/p.jpg');
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
select 'b1 voit photos de A: ' || count(*) from storage.objects;

\echo '== invitation expirée'
reset role;
update invitations set expires_at = now() - interval '1 day', accepted_by = null;
insert into auth.users values ('44444444-4444-4444-4444-444444444444', 'c@x.tn', '{}');
set role authenticated;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
select accept_invitation(:'code');

\echo '== produits lookup-product (phase 3)'
reset role;
-- La fonction serveur (clé de service) écrit le catalogue et les choix d'un foyer.
insert into products (barcode, name, source) values ('6194002410107', 'Eau', 'off');
insert into products (barcode, name, source, household_id)
  select '6194002410107', 'Eau (copie foyer)', 'web', household_id from profiles
  where id = '11111111-1111-1111-1111-111111111111';
select 'même code-barres dans le catalogue et un foyer: ok';
select 'deuxième fiche catalogue avec le même code-barres:';
insert into products (barcode, name, source) values ('6194002410107', 'Doublon', 'off');
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
select 'a1 écrit une fiche web directement:';
insert into products (household_id, name, source) values (my_household_id(), 'web', 'web');
select 'a1 voit les fiches 6194002410107: ' || count(*) from products where barcode = '6194002410107';
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
select 'b1 voit les fiches 6194002410107: ' || count(*) from products where barcode = '6194002410107';

\echo '== remplacements et notifications (phase 6)'
reset role;
update profiles set display_name = 'Amel' where id = '11111111-1111-1111-1111-111111111111';
insert into products (household_id, name, brand, source)
  select household_id, 'ماء 0.5', 'Safia', 'manual' from profiles where id = '11111111-1111-1111-1111-111111111111';
-- a1 (demandeur) crée deux articles ; a2 fera les courses.
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
update households set substitution_delay_minutes = 2;
select 'délai 7 min refusé:';
update households set substitution_delay_minutes = 7;
insert into list_items (list_id, label, created_by, substitution_rule, product_id)
  select l.id, 'Safia 1.5', auth.uid(), 'same_brand', p.id from shopping_lists l, products p
  where p.name = 'ماء' and p.source = 'manual';
insert into list_items (list_id, label, created_by, substitution_rule)
  select l.id, 'Yaourt', auth.uid(), 'none' from shopping_lists l;
insert into list_items (list_id, label, created_by, substitution_rule)
  select l.id, 'Pain', auth.uid(), 'shopper_choice' from shopping_lists l;
update shopping_lists set status = 'sent';
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
update shopping_lists set status = 'shopping', shopper_id = auth.uid();

\echo '-- a2 propose trois remplacements'
insert into substitutions (item_id, proposed_product_id, proposed_label, status)
  select i.id, p.id, 'Safia 0.5', 'accepted' from list_items i, products p
  where i.label = 'Safia 1.5' and p.name = 'ماء 0.5';
insert into substitutions (item_id, proposed_label)
  select id, 'Yaourt Délice' from list_items where label = 'Yaourt';
insert into substitutions (item_id, proposed_label)
  select id, 'Pain complet' from list_items where label = 'Pain';
select 'statut forcé par le serveur: ' || string_agg(distinct status, ',') from substitutions;
select 'liste recopiée: ' || bool_and(list_id is not null) from substitutions;
select 'marque lue du produit: ' || proposed_brand from substitutions where proposed_label = 'Safia 0.5';
select 'échéance 2 min: ' || bool_and(expires_at - created_at = interval '2 minutes') from substitutions;
select 'deuxième proposition en attente refusée:';
insert into substitutions (item_id, proposed_label) select id, 'x' from list_items where label = 'Pain';
select 'a2 modifie une proposition directement:';
update substitutions set status = 'accepted';

\echo '-- b1 ne voit ni ne décide'
set request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';
select 'b1 voit propositions: ' || count(*) from substitutions;
select decide_substitution((select id from substitutions limit 1), true);

\echo '-- a1 refuse le yaourt'
reset role;
select id as yaourt_sub from substitutions where proposed_label = 'Yaourt Délice' \gset
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
select 'décision: ' || decide_substitution(:'yaourt_sub', false);
select 'yaourt: ' || status from list_items where label = 'Yaourt';
select 'deuxième décision:';
select decide_substitution(:'yaourt_sub', true);

\echo '-- échéance dépassée : la règle s''applique'
reset role;
update substitutions set expires_at = now() - interval '1 second' where status = 'pending';
select 'appliquées: ' || apply_expired_substitutions();
select label || ': ' || i.status || ' / ' || s.status from list_items i join substitutions s on s.item_id = i.id
  where i.label in ('Safia 1.5', 'Pain') order by label;
-- Même marque mais l'article n'a pas de marque → refusée.
set role authenticated;
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
update list_items set status = 'pending' where label = 'Yaourt';
update list_items set substitution_rule = 'same_brand' where label = 'Yaourt';
insert into substitutions (item_id, proposed_label, proposed_brand) select id, 'Yaourt', 'Délice' from list_items where label = 'Yaourt';
reset role;
update substitutions set expires_at = now() - interval '1 second' where status = 'pending';
select 'appliquées: ' || apply_expired_substitutions();
select 'yaourt sans marque: ' || status from list_items where label = 'Yaourt';
set role authenticated;
select 'a2 lance la règle lui-même:';
select apply_expired_substitutions();

\echo '-- fin des courses et événements'
update shopping_lists set status = 'done';
reset role;
select kind || ' → ' || (select string_agg(left(r::text, 2), ',') from unnest(recipients) r)
  || ' (par ' || left(actor_id::text, 2) || ')'
  from notification_events order by created_at, kind;
set role authenticated;
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
select 'a1 lit les événements:';
select count(*) from notification_events;

\echo '== hors-ligne : la dernière modification gagne (phase 7)'
set request.jwt.claim.sub = '22222222-2222-2222-2222-222222222222';
-- a2 trouve le pain à 10:10 ; a1 avait changé la quantité à 10:00 sans réseau.
update list_items set status = 'found', changed_at = now() + interval '10 minutes' where label = 'Pain';
set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
update list_items set status = 'pending', quantity = 3, changed_at = now() + interval '5 minutes' where label = 'Pain';
select 'pain après la modification en retard: ' || status || ', quantité ' || quantity from list_items where label = 'Pain';
update list_items set quantity = 4, changed_at = now() + interval '20 minutes' where label = 'Pain';
select 'pain après une modification plus récente: ' || status || ', quantité ' || quantity from list_items where label = 'Pain';

\echo '== export et suppression du compte'
reset role;
select 'export a1: ' || (e->'account'->>'email') || ', ' || jsonb_array_length(e->'household'->'members') || ' membres, '
  || jsonb_array_length(e->'lists') || ' liste, ' || jsonb_array_length(e->'lists'->0->'items') || ' articles, produit: '
  || (select string_agg(i->'product'->>'brand', ',') from jsonb_array_elements(e->'lists'->0->'items') i)
  from (select export_account('11111111-1111-1111-1111-111111111111') e) x;
select 'export sans raw: ' || not (export_account('11111111-1111-1111-1111-111111111111')::text like '%"raw"%');
set role authenticated;
select 'a1 appelle export_account:';
select export_account('22222222-2222-2222-2222-222222222222');
select 'a1 appelle delete_account_data:';
select delete_account_data('22222222-2222-2222-2222-222222222222');
reset role;
select 'a2 supprimé, foyer gardé: ' || coalesce(delete_account_data('22222222-2222-2222-2222-222222222222')::text, 'null');
delete from auth.users where id = '22222222-2222-2222-2222-222222222222';
select 'listes de A toujours là: ' || count(*) from shopping_lists l join profiles p on p.household_id = l.household_id
  where p.id = '11111111-1111-1111-1111-111111111111';
select 'articles sans auteur gardés: ' || count(*) from list_items where label = 'Pain';
select 'a1 dernier membre, foyer supprimé: ' || (delete_account_data('11111111-1111-1111-1111-111111111111') is not null);
select 'listes restantes de A: ' || count(*) from shopping_lists where title = 'Samedi';
select 'produits manuels de A restants: ' || count(*) from products where name in ('ماء', 'ماء 0.5');
