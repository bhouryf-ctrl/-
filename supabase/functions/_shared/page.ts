// Lecture d'une page produit collée par l'utilisateur (lien de magasin en ligne).

import { cleanBarcode, cleanText, cleanUrl, parseSize, type Product } from "./product.ts";
import type { Fetch } from "./off.ts";

const MAX_BYTES = 1_500_000;
const MAX_REDIRECTS = 3;

/** Refuse les adresses locales ou privées (le lien vient de l'utilisateur). */
export function isPublicHttpUrl(raw: string): boolean {
  let u: URL;
  try {
    u = new URL(raw);
  } catch {
    return false;
  }
  if (u.protocol !== "https:" && u.protocol !== "http:") return false;
  if (u.username || u.password) return false;
  if (u.port && !["80", "443"].includes(u.port)) return false;
  const host = u.hostname.toLowerCase().replace(/^\[|\]$/g, "");
  if (!host.includes(".") || host.endsWith(".local") || host.endsWith(".internal") ||
    host.endsWith(".localhost")) return false;
  if (host.includes(":")) return false; // IPv6 littérale : refusée
  const ipv4 = host.match(/^(\d+)\.(\d+)\.(\d+)\.(\d+)$/);
  if (ipv4) {
    const [a, b] = [Number(ipv4[1]), Number(ipv4[2])];
    if (a === 10 || a === 127 || a === 0 || a >= 224) return false;
    if (a === 169 && b === 254) return false;
    if (a === 172 && b >= 16 && b <= 31) return false;
    if (a === 192 && b === 168) return false;
    if (a === 100 && b >= 64 && b <= 127) return false;
  }
  return true;
}

export interface Page {
  url: string;
  html: string;
}

/** Télécharge la page en suivant au plus 3 redirections, toutes vérifiées. */
export async function fetchPage(rawUrl: string, fetchFn: Fetch = fetch): Promise<Page> {
  let url = rawUrl;
  for (let i = 0; i <= MAX_REDIRECTS; i++) {
    if (!isPublicHttpUrl(url)) throw new Error("url_not_allowed");
    const res = await fetchFn(url, {
      redirect: "manual",
      headers: {
        "User-Agent": "Mozilla/5.0 (compatible; AlQadhiya/0.3)",
        Accept: "text/html,application/xhtml+xml",
      },
      signal: AbortSignal.timeout(10000),
    });
    if (res.status >= 300 && res.status < 400) {
      const next = res.headers.get("location");
      if (!next) throw new Error("page_unreachable");
      url = new URL(next, url).toString();
      continue;
    }
    if (!res.ok) throw new Error("page_unreachable");
    const type = res.headers.get("content-type") ?? "";
    if (!type.includes("html")) throw new Error("page_not_html");
    const html = await readLimited(res, MAX_BYTES);
    return { url, html };
  }
  throw new Error("page_unreachable");
}

async function readLimited(res: Response, max: number): Promise<string> {
  if (!res.body) return "";
  const reader = res.body.getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;
  while (total < max) {
    const { done, value } = await reader.read();
    if (done) break;
    chunks.push(value);
    total += value.length;
  }
  await reader.cancel().catch(() => {});
  const all = new Uint8Array(Math.min(total, max));
  let offset = 0;
  for (const c of chunks) {
    const part = c.subarray(0, Math.min(c.length, all.length - offset));
    all.set(part, offset);
    offset += part.length;
    if (offset >= all.length) break;
  }
  return new TextDecoder().decode(all);
}

function decodeEntities(s: string): string {
  return s
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
    .replace(/&#x([0-9a-f]+);/gi, (_, n) => String.fromCodePoint(parseInt(n, 16)))
    .replace(/&quot;/g, '"').replace(/&#39;|&apos;/g, "'")
    .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&");
}

function meta(html: string, key: string): string | null {
  const re = new RegExp(
    `<meta[^>]+(?:property|name)=["']${key}["'][^>]*>`,
    "i",
  );
  const tag = html.match(re)?.[0];
  const content = tag?.match(/content=["']([^"']*)["']/i)?.[1];
  return content ? decodeEntities(content) : null;
}

function firstString(v: unknown): string | null {
  if (typeof v === "string") return v;
  if (Array.isArray(v)) return firstString(v[0]);
  if (v && typeof v === "object") {
    const o = v as Record<string, unknown>;
    return firstString(o.url ?? o.contentUrl ?? o.name);
  }
  return null;
}

/** Cherche un objet schema.org Product dans les blocs JSON-LD. */
export function findJsonLdProduct(html: string): Record<string, unknown> | null {
  const blocks = html.matchAll(
    /<script[^>]+type=["']application\/ld\+json["'][^>]*>([\s\S]*?)<\/script>/gi,
  );
  for (const b of blocks) {
    let data: unknown;
    try {
      data = JSON.parse(b[1].trim());
    } catch {
      continue;
    }
    const stack: unknown[] = [data];
    while (stack.length) {
      const cur = stack.pop();
      if (Array.isArray(cur)) {
        stack.push(...cur);
      } else if (cur && typeof cur === "object") {
        const o = cur as Record<string, unknown>;
        const type = o["@type"];
        if (type === "Product" || (Array.isArray(type) && type.includes("Product"))) return o;
        if (o["@graph"]) stack.push(o["@graph"]);
      }
    }
  }
  return null;
}

/** Extraction sans modèle : JSON-LD puis balises Open Graph. */
export function extractFromHtml(page: Page): Product | null {
  const ld = findJsonLdProduct(page.html);
  const title = page.html.match(/<title[^>]*>([\s\S]*?)<\/title>/i)?.[1];
  const name = cleanText(ld ? firstString(ld.name) : null) ??
    cleanText(meta(page.html, "og:title")) ?? cleanText(title ? decodeEntities(title) : null);
  if (!name) return null;
  const brand = ld ? cleanText(firstString(ld.brand), 100) : null;
  const image = cleanUrl(absolute(ld ? firstString(ld.image) : null, page.url)) ??
    cleanUrl(absolute(meta(page.html, "og:image"), page.url));
  const barcode = ld
    ? cleanBarcode(ld.gtin13 ?? ld.gtin ?? ld.gtin12 ?? ld.gtin8 ?? ld.gtin14)
    : null;
  const size = parseSize(name) ?? parseSize(ld ? firstString(ld.size ?? ld.weight) : null);
  return {
    brand,
    name,
    variant: null,
    size_value: size?.value ?? null,
    size_unit: size?.unit ?? null,
    barcode,
    image_url: image,
    source: "web",
    source_url: page.url,
  };
}

function absolute(src: string | null, base: string): string | null {
  if (!src) return null;
  try {
    return new URL(src, base).toString();
  } catch {
    return null;
  }
}

/** Texte lisible de la page, raccourci, pour le modèle. */
export function pageText(html: string, max = 12000): string {
  return decodeEntities(
    html
      .replace(/<script[\s\S]*?<\/script>/gi, " ")
      .replace(/<style[\s\S]*?<\/style>/gi, " ")
      .replace(/<[^>]+>/g, " "),
  ).replace(/\s+/g, " ").trim().slice(0, max);
}
