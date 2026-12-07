// Client Open Food Facts : fiche par code-barres et recherche par nom.

import { cleanBarcode, cleanText, cleanUrl, parseSize, type Product } from "./product.ts";

const OFF_BASE = "https://world.openfoodfacts.org";
// Nom générique : aucune donnée personnelle dans les en-têtes.
export const USER_AGENT = "AlQadhiya/0.3 (shared grocery list app)";
const FIELDS = [
  "code", "product_name", "product_name_fr", "product_name_ar", "generic_name",
  "brands", "quantity", "image_front_url", "image_url",
].join(",");

export type Fetch = typeof fetch;

/** Transforme une fiche Open Food Facts en Product ; null si elle n'a pas de nom. */
export function mapOffProduct(p: Record<string, unknown>, fallbackCode?: string): Product | null {
  const name = cleanText(p.product_name_fr) ?? cleanText(p.product_name) ??
    cleanText(p.product_name_ar) ?? cleanText(p.generic_name);
  if (!name) return null;
  const brand = typeof p.brands === "string" ? cleanText(p.brands.split(",")[0], 100) : null;
  const size = parseSize(typeof p.quantity === "string" ? p.quantity : null);
  const barcode = cleanBarcode(p.code) ?? cleanBarcode(fallbackCode);
  return {
    brand,
    name,
    variant: null,
    size_value: size?.value ?? null,
    size_unit: size?.unit ?? null,
    barcode,
    image_url: cleanUrl(p.image_front_url) ?? cleanUrl(p.image_url),
    source: "off",
    source_url: barcode ? `${OFF_BASE}/product/${barcode}` : null,
  };
}

async function getJson(fetchFn: Fetch, url: string): Promise<Record<string, unknown> | null> {
  const res = await fetchFn(url, {
    headers: { "User-Agent": USER_AGENT, Accept: "application/json" },
    signal: AbortSignal.timeout(8000),
  });
  if (res.status === 404) return null;
  if (!res.ok) throw new Error(`off_http_${res.status}`);
  return await res.json();
}

/** Cherche un code-barres ; null si Open Food Facts ne le connaît pas. */
export async function offByBarcode(
  barcode: string,
  fetchFn: Fetch = fetch,
): Promise<{ product: Product; raw: Record<string, unknown> } | null> {
  const body = await getJson(fetchFn, `${OFF_BASE}/api/v2/product/${barcode}.json?fields=${FIELDS}`);
  if (!body || body.status !== 1 || typeof body.product !== "object" || body.product == null) {
    return null;
  }
  const raw = body.product as Record<string, unknown>;
  const product = mapOffProduct(raw, barcode);
  return product ? { product, raw } : null;
}

/** Recherche plein texte ; renvoie au plus `limit` produits qui ont une photo. */
export async function offSearch(query: string, limit = 3, fetchFn: Fetch = fetch): Promise<Product[]> {
  const params = new URLSearchParams({
    search_terms: query,
    search_simple: "1",
    action: "process",
    json: "1",
    page_size: "12",
    fields: FIELDS,
  });
  const body = await getJson(fetchFn, `${OFF_BASE}/cgi/search.pl?${params}`);
  const items = Array.isArray(body?.products) ? body!.products as Record<string, unknown>[] : [];
  return items
    .map((p) => mapOffProduct(p))
    .filter((p): p is Product => p != null && p.image_url != null)
    .slice(0, limit);
}
