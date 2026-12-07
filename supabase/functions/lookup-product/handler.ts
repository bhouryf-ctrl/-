// lookup-product : retrouve un produit par code-barres, nom, lien ou photo,
// et enregistre la proposition choisie par le demandeur.
//
// Requête POST (JSON), avec le jeton de l'utilisateur dans Authorization :
//   { "mode": "barcode", "barcode": "6194002410107" }
//   { "mode": "name", "query": "cornflakes", "exclude": ["Kellogg's Corn Flakes 375 g"] }
//   { "mode": "url", "url": "https://..." }
//   { "mode": "photo", "image": "<base64>", "media_type": "image/jpeg" }
//   { "mode": "save", "product": { ...proposition... } }
// Réponse : { "products": [...] } ou { "product": {...} } pour save ;
// en cas d'échec : { "error": "<code>" }.

import {
  askForProducts, type MessagesApi, nameRequest, pageRequest, photoRequest,
} from "../_shared/claude.ts";
import { type Fetch, offByBarcode, offSearch } from "../_shared/off.ts";
import { extractFromHtml, fetchPage, pageText } from "../_shared/page.ts";
import {
  cleanBarcode, cleanText, cleanUrl, dedupe, type Product, productKey, toProduct,
} from "../_shared/product.ts";
import type { ProductStore } from "../_shared/store.ts";

export interface Deps {
  store: ProductStore;
  /** null quand ANTHROPIC_API_KEY n'est pas configurée : on se limite à Open Food Facts. */
  claude: MessagesApi | null;
  fetch: Fetch;
}

const MAX_PROPOSALS = 3;
const MAX_IMAGE_BASE64 = 7_000_000; // ≈ 5 Mo d'image
const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;

export class LookupError extends Error {
  constructor(readonly code: string, readonly status: number) {
    super(code);
  }
}

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

export async function handle(req: Request, deps: Deps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  const caller = token ? await deps.store.caller(token) : null;
  if (!caller) return json({ error: "unauthorized" }, 401);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }

  try {
    switch (body.mode) {
      case "barcode":
        return json({ products: await byBarcode(body, caller.householdId, deps) });
      case "name":
        return json({ products: await byName(body, deps) });
      case "url":
        return json({ products: await byUrl(body, deps) });
      case "photo":
        return json({ products: await byPhoto(body, deps) });
      case "save":
        return json({ product: await save(body, caller.householdId, deps) });
      default:
        return json({ error: "bad_request" }, 400);
    }
  } catch (e) {
    if (e instanceof LookupError) return json({ error: e.code }, e.status);
    if (e instanceof Error && ["url_not_allowed", "page_unreachable", "page_not_html"].includes(e.message)) {
      return json({ error: e.message }, 422);
    }
    console.error("lookup-product failed", e);
    return json({ error: "lookup_failed" }, 502);
  }
}

async function byBarcode(body: Record<string, unknown>, householdId: string | null, deps: Deps) {
  const barcode = cleanBarcode(body.barcode);
  if (!barcode) throw new LookupError("bad_barcode", 400);
  const cached = await deps.store.findByBarcode(barcode, householdId);
  if (cached) return [cached];
  const off = await offByBarcode(barcode, deps.fetch);
  if (!off) throw new LookupError("not_found", 404);
  return [await deps.store.saveCatalog(off.product, off.raw)];
}

function readExclude(body: Record<string, unknown>): string[] {
  return Array.isArray(body.exclude)
    ? body.exclude.map((e) => cleanText(e, 200)).filter((e): e is string => e != null).slice(0, 30)
    : [];
}

/** Libellé court d'une proposition, renvoyé par le client dans `exclude`. */
export function describe(p: Product): string {
  return [p.brand, p.name, p.variant, p.size_value != null ? `${p.size_value} ${p.size_unit ?? ""}` : null]
    .filter(Boolean).join(" ").trim();
}

async function byName(body: Record<string, unknown>, deps: Deps): Promise<Product[]> {
  const query = cleanText(body.query, 100);
  if (!query) throw new LookupError("bad_query", 400);
  return await searchByName(query, readExclude(body), deps);
}

async function searchByName(query: string, exclude: string[], deps: Deps): Promise<Product[]> {
  const excluded = new Set(exclude.map((e) => e.toLowerCase()));
  const keep = (p: Product) => !excluded.has(describe(p).toLowerCase());

  const hints = (await offSearch(query, 6, deps.fetch).catch(() => [])).filter(keep);
  let found: Product[] = [];
  if (deps.claude) {
    found = await askForProducts(deps.claude, {
      content: nameRequest(query, MAX_PROPOSALS, exclude, hints.slice(0, MAX_PROPOSALS)),
      webSearch: true,
      source: "web",
      limit: MAX_PROPOSALS,
    });
    found = await Promise.all(found.map((p) => completeFromOff(p, deps)));
  }
  const all = dedupe([...found, ...hints]).filter(keep);
  // Les propositions avec photo d'abord.
  all.sort((a, b) => Number(b.image_url != null) - Number(a.image_url != null));
  return all.slice(0, MAX_PROPOSALS);
}

/** Si le code-barres est connu d'Open Food Facts, on prend sa fiche (photo officielle). */
async function completeFromOff(p: Product, deps: Deps): Promise<Product> {
  if (!p.barcode) return p;
  const off = await offByBarcode(p.barcode, deps.fetch).catch(() => null);
  if (!off) return p;
  return {
    ...p,
    brand: p.brand ?? off.product.brand,
    size_value: p.size_value ?? off.product.size_value,
    size_unit: p.size_value != null ? p.size_unit : off.product.size_unit,
    image_url: off.product.image_url ?? p.image_url,
  };
}

async function byUrl(body: Record<string, unknown>, deps: Deps): Promise<Product[]> {
  const url = cleanUrl(body.url);
  if (!url) throw new LookupError("bad_url", 400);
  const page = await fetchPage(url, deps.fetch);
  let product = extractFromHtml(page);

  const incomplete = !product || !product.brand || !product.image_url || product.size_value == null;
  if (incomplete && deps.claude) {
    const [read] = await askForProducts(deps.claude, {
      content: pageRequest(page.url, pageText(page.html)),
      webSearch: false,
      source: "web",
      limit: 1,
      effort: "low",
    });
    if (read) {
      product = {
        ...read,
        // Ce que la page dit explicitement passe avant la lecture du modèle.
        name: product?.name && !product.name.includes("|") ? product.name : read.name,
        brand: product?.brand ?? read.brand,
        barcode: product?.barcode ?? read.barcode,
        image_url: product?.image_url ?? read.image_url,
        size_value: product?.size_value ?? read.size_value,
        size_unit: product?.size_value != null ? product.size_unit : read.size_unit,
        source_url: page.url,
      };
    }
  }
  if (!product) throw new LookupError("not_found", 404);
  return [await completeFromOff(product, deps)];
}

async function byPhoto(body: Record<string, unknown>, deps: Deps): Promise<Product[]> {
  const image = typeof body.image === "string" ? body.image.replace(/\s/g, "") : "";
  const mediaType = IMAGE_TYPES.find((t) => t === body.media_type);
  if (!image || !mediaType || image.length > MAX_IMAGE_BASE64 || !/^[A-Za-z0-9+/=]+$/.test(image)) {
    throw new LookupError("bad_image", 400);
  }
  if (!deps.claude) throw new LookupError("photo_unavailable", 503);

  const [read] = await askForProducts(deps.claude, {
    content: photoRequest(image, mediaType),
    webSearch: false,
    source: "photo",
    limit: 1,
    effort: "low",
  });
  if (!read) throw new LookupError("not_found", 404);

  if (read.barcode) {
    const off = await offByBarcode(read.barcode, deps.fetch).catch(() => null);
    if (off) return [off.product];
  }
  // Compléter avec une recherche web pour trouver une photo officielle.
  const query = describe({ ...read, variant: read.variant });
  const more = await searchByName(query, [], deps).catch(() => []);
  const first = more.find((p) => similar(p, read));
  const enriched: Product = first
    ? { ...read, image_url: first.image_url, source_url: first.source_url, barcode: read.barcode ?? first.barcode }
    : read;
  return dedupe([enriched, ...more.filter((p) => productKey(p) !== productKey(enriched))])
    .slice(0, MAX_PROPOSALS);
}

/** Même marque et nom proche : la photo trouvée sur le web peut servir. */
function similar(a: Product, b: Product): boolean {
  const norm = (s: string | null) => (s ?? "").toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");
  if (!a.image_url) return false;
  if (norm(a.brand) !== norm(b.brand) || !norm(a.brand)) return false;
  const na = norm(a.name), nb = norm(b.name);
  return na.includes(nb) || nb.includes(na);
}

async function save(body: Record<string, unknown>, householdId: string | null, deps: Deps) {
  if (!householdId) throw new LookupError("no_household", 403);
  const raw = body.product;
  if (!raw || typeof raw !== "object") throw new LookupError("bad_product", 400);
  const r = raw as Record<string, unknown>;
  const source = r.source === "photo" ? "photo" : r.source === "off" ? "off" : "web";

  // Une fiche Open Food Facts est relue à la source, jamais recopiée du client.
  const barcode = cleanBarcode(r.barcode);
  if (barcode) {
    const cached = await deps.store.findByBarcode(barcode, householdId);
    if (cached) return cached;
    if (source === "off") {
      const off = await offByBarcode(barcode, deps.fetch);
      if (off) return await deps.store.saveCatalog(off.product, off.raw);
    }
  }
  const product = toProduct(r, source === "off" ? "web" : source);
  if (!product) throw new LookupError("bad_product", 400);
  return await deps.store.saveForHousehold(product, householdId);
}

