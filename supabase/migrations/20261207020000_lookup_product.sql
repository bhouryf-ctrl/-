-- Phase 3 : produits trouvés par lookup-product.
-- Le catalogue partagé (household_id null) ne reçoit que les fiches Open Food Facts
-- écrites par la fonction serveur. Une proposition web ou photo validée par un foyer
-- reste privée à ce foyer, même si elle porte un code-barres.

alter table public.products drop constraint if exists products_barcode_key;
create unique index if not exists products_barcode_catalog_key
  on public.products (barcode) where household_id is null and barcode is not null;
create unique index if not exists products_barcode_household_key
  on public.products (household_id, barcode) where household_id is not null and barcode is not null;

