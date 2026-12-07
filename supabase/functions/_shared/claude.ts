// Appels à Claude pour reconnaître un produit (nom, page web ou photo d'emballage).
// La clé ANTHROPIC_API_KEY reste côté serveur (secret Supabase).

import Anthropic from "npm:@anthropic-ai/sdk@1.17.0";
import { dedupe, type Product, type ProductSource, toProduct } from "./product.ts";

export const MODEL = "claude-opus-5-5";
const MAX_RESUMES = 4;

/** Ce dont on a besoin du client Anthropic (remplaçable dans les tests). */
export interface MessagesApi {
  create(
    params: Anthropic.Beta.Messages.MessageCreateParamsNonStreaming,
  ): Promise<Anthropic.Beta.Messages.BetaMessage>;
}

export function defaultMessagesApi(): MessagesApi {
  const client = new Anthropic(); // lit ANTHROPIC_API_KEY
  return { create: (params) => client.beta.messages.create(params) };
}

const nullable = (type: string) => ({ type: [type, "null"] });

const SUBMIT_TOOL: Anthropic.Beta.Messages.BetaTool = {
  name: "submit_products",
  description:
    "Return the grocery products you identified. Call it exactly once, at the end, " +
    "with an empty list if nothing fits.",
  strict: true,
  input_schema: {
    type: "object",
    properties: {
      products: {
        type: "array",
        items: {
          type: "object",
          properties: {
            brand: nullable("string"),
            name: { type: "string" },
            variant: nullable("string"),
            size_value: nullable("number"),
            size_unit: { type: ["string", "null"], enum: ["g", "kg", "ml", "cl", "l", "piece", null] },
            barcode: nullable("string"),
            image_url: nullable("string"),
            source_url: nullable("string"),
          },
          required: [
            "brand", "name", "variant", "size_value", "size_unit", "barcode", "image_url", "source_url",
          ],
          additionalProperties: false,
        },
      },
    },
    required: ["products"],
    additionalProperties: false,
  },
};

const SYSTEM = `You identify packaged grocery products for a shared shopping list app used in Tunisia.
Products are often Tunisian brands (Safia, Délice, Vitalait, Saïda, Jadida, Sabrine, Major, El Mazraa...) or international brands sold in Tunisian supermarkets.
For every product give the brand, the product name as printed on the pack (French or Arabic, as on the pack), the variant (flavour, type) if any, the pack size as a number and unit, the EAN barcode if you know it for sure, a direct URL of an official or retailer product photo (a .jpg/.png/.webp image file URL, never a web page), and the page where you found it.
Never invent a barcode or an image URL: use null when you are not sure.
When you are done, call submit_products once.`;

export interface AskOptions {
  /** Contenu du message utilisateur (texte et/ou image). */
  content: Anthropic.Beta.Messages.BetaContentBlockParam[];
  webSearch: boolean;
  source: ProductSource;
  limit: number;
  effort?: "low" | "medium" | "high";
}

/** Lance la conversation, gère pause_turn, et lit l'appel à submit_products. */
export async function askForProducts(api: MessagesApi, opts: AskOptions): Promise<Product[]> {
  const tools: Anthropic.Beta.Messages.BetaToolUnion[] = [SUBMIT_TOOL];
  if (opts.webSearch) {
    tools.push({ type: "web_search_20260318", name: "web_search", max_uses: 5 });
  }
  const messages: Anthropic.Beta.Messages.BetaMessageParam[] = [
    { role: "user", content: opts.content },
  ];
  let container: string | undefined;

  for (let i = 0; i <= MAX_RESUMES; i++) {
    const response = await api.create({
      model: MODEL,
      max_tokens: 16000,
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      system: SYSTEM,
      output_config: { effort: opts.effort ?? "medium" },
      tools,
      tool_choice: { type: "auto" },
      messages,
      ...(container ? { container } : {}),
    });
    if (response.container?.id) container = response.container.id;

    const call = response.content.find(
      (b): b is Anthropic.Beta.Messages.BetaToolUseBlock =>
        b.type === "tool_use" && b.name === SUBMIT_TOOL.name,
    );
    if (call) return readProducts(call.input, opts.source, opts.limit);

    if (response.stop_reason === "pause_turn") {
      messages.push({ role: "assistant", content: response.content });
      continue;
    }
    // refusal, max_tokens ou fin sans appel : aucune proposition.
    return [];
  }
  return [];
}

export function readProducts(input: unknown, source: ProductSource, limit: number): Product[] {
  const list = (input as { products?: unknown })?.products;
  if (!Array.isArray(list)) return [];
  const products = list
    .filter((p): p is Record<string, unknown> => p != null && typeof p === "object")
    .map((p) => toProduct(p, source))
    .filter((p): p is Product => p != null);
  return dedupe(products).slice(0, limit);
}

export function excludeLine(exclude: string[]): string {
  return exclude.length
    ? `\nThe user already saw and rejected these, propose different ones: ${exclude.join(" ; ")}.`
    : "";
}

export function nameRequest(query: string, limit: number, exclude: string[], hints: Product[]) {
  const hintText = hints.length
    ? `\nCandidates from Open Food Facts (use them if they fit, they come with photos):\n${
      hints.map((h) => JSON.stringify(h)).join("\n")
    }`
    : "";
  return [{
    type: "text" as const,
    text: `The user typed this item for their shopping list: "${query}".
Search the web and propose up to ${limit} distinct packaged products sold in Tunisia that match it, the most common first, each with a product photo URL.${hintText}${
      excludeLine(exclude)
    }`,
  }];
}

export function pageRequest(url: string, text: string) {
  return [{
    type: "text" as const,
    text: `The user pasted this product page: ${url}
Here is the text of the page:
<page>
${text}
</page>
Identify the single product sold on this page.`,
  }];
}

export function photoRequest(base64: string, mediaType: "image/jpeg" | "image/png" | "image/webp") {
  return [
    { type: "image" as const, source: { type: "base64" as const, media_type: mediaType, data: base64 } },
    {
      type: "text" as const,
      text: "This is a photo of a grocery product taken by the user. Read the pack: brand, product name, variant, size and the barcode digits only if they are fully readable. Leave image_url and source_url null. Return one product.",
    },
  ];
}
