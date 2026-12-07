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
