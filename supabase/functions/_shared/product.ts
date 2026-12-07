// Fiche produit renvoyée par lookup-product, et petites fonctions de nettoyage.

export type ProductSource = "off" | "web" | "photo";

export interface Product {
  id?: string;
  brand: string | null;
  name: string;
  variant: string | null;
  size_value: number | null;
  size_unit: string | null;
  barcode: string | null;
  image_url: string | null;
  source: ProductSource;
  source_url: string | null;
}

/** Unités de format acceptées pour `products.size_unit`. */
export const SIZE_UNITS = ["g", "kg", "ml", "l", "piece"] as const;
export type SizeUnit = typeof SIZE_UNITS[number];

const UNIT_ALIASES: Record<string, [SizeUnit, number]> = {
  g: ["g", 1], gr: ["g", 1], grs: ["g", 1], gramme: ["g", 1], grammes: ["g", 1],
  "غ": ["g", 1], "غرام": ["g", 1],
  kg: ["kg", 1], kilo: ["kg", 1], kilos: ["kg", 1], "كغ": ["kg", 1], "كيلو": ["kg", 1],
  mg: ["g", 0.001],
  ml: ["ml", 1], "مل": ["ml", 1],
  cl: ["ml", 10],
  dl: ["ml", 100],
  l: ["l", 1], lt: ["l", 1], litre: ["l", 1], litres: ["l", 1], liter: ["l", 1], "ل": ["l", 1], "لتر": ["l", 1],
  piece: ["piece", 1], pieces: ["piece", 1], pcs: ["piece", 1], "pièce": ["piece", 1], "pièces": ["piece", 1],
  u: ["piece", 1], unit: ["piece", 1], units: ["piece", 1], "x": ["piece", 1],
};

/** Ramène une unité libre à g, kg, ml, l ou piece ; null si inconnue. */
export function normalizeSizeUnit(raw: string | null | undefined): [SizeUnit, number] | null {
  if (!raw) return null;
  const key = raw.trim().toLowerCase().replace(/\.$/, "");
  return UNIT_ALIASES[key] ?? null;
}

/**
 * Lit un format comme « 500 g », « 1,5 L », « 33cl », « 6 x 1.5 l » ou « 1 kg e ».
 * Pour un lot (6 x 1,5 l) on garde le format d'une unité.
 */
export function parseSize(raw: string | null | undefined): { value: number; unit: SizeUnit } | null {
  if (!raw) return null;
  const text = raw.toLowerCase().replace(/,/g, ".");
  const re = /(\d+(?:\.\d+)?)\s*([a-zà-ÿ؀-ۿ]+)/g;
  for (const m of text.matchAll(re)) {
    const unit = normalizeSizeUnit(m[2]);
    if (!unit || unit[0] === "piece") continue;
    const value = round(parseFloat(m[1]) * unit[1]);
    if (value > 0) return { value, unit: unit[0] };
  }
  return null;
}

function round(n: number): number {
  return Math.round(n * 1000) / 1000;
}

/** Garde un code EAN-8, UPC-A (12), EAN-13 ou GTIN-14 ; null sinon. */
export function cleanBarcode(raw: unknown): string | null {
  if (typeof raw !== "string" && typeof raw !== "number") return null;
  const digits = String(raw).replace(/\D/g, "");
  return [8, 12, 13, 14].includes(digits.length) ? digits : null;
}

export function cleanText(raw: unknown, max = 200): string | null {
  if (typeof raw !== "string") return null;
  const t = raw.replace(/\s+/g, " ").trim();
  return t ? t.slice(0, max) : null;
}

/** Accepte seulement une URL http(s) bien formée. */
export function cleanUrl(raw: unknown): string | null {
  if (typeof raw !== "string") return null;
  try {
    const u = new URL(raw.trim());
    return u.protocol === "https:" || u.protocol === "http:" ? u.toString() : null;
  } catch {
    return null;
  }
}

/** Valide un objet venu du client ou du modèle et le transforme en Product. */
export function toProduct(raw: Record<string, unknown>, source: ProductSource): Product | null {
  const name = cleanText(raw.name);
  if (!name) return null;
  let sizeValue = typeof raw.size_value === "number" && raw.size_value > 0 ? raw.size_value : null;
  let sizeUnit: string | null = null;
  const unit = normalizeSizeUnit(cleanText(raw.size_unit, 20));
  if (sizeValue != null && unit) {
    sizeValue = round(sizeValue * unit[1]);
    sizeUnit = unit[0];
  } else {
    sizeValue = null;
  }
  return {
    brand: cleanText(raw.brand, 100),
    name,
    variant: cleanText(raw.variant, 100),
    size_value: sizeValue,
    size_unit: sizeUnit,
    barcode: cleanBarcode(raw.barcode),
    image_url: cleanUrl(raw.image_url),
    source,
    source_url: cleanUrl(raw.source_url),
  };
}

/** Clé pour éviter les doublons entre propositions. */
export function productKey(p: Product): string {
  if (p.barcode) return `b:${p.barcode}`;
  return `n:${[p.brand, p.name, p.variant, p.size_value, p.size_unit].join("|").toLowerCase()}`;
}

export function dedupe(products: Product[]): Product[] {
  const seen = new Set<string>();
  return products.filter((p) => {
    const k = productKey(p);
    if (seen.has(k)) return false;
    seen.add(k);
    return true;
  });
}
