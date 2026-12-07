// Extraction des articles d'une phrase dictée (F15), avec Claude et une sortie JSON imposée.

import type Anthropic from "npm:@anthropic-ai/sdk@1.17.0";
import { type MessagesApi, MODEL } from "./claude.ts";

export const ITEM_UNITS = ["kg", "g", "piece", "l", "pack"] as const;
export type ItemUnit = typeof ITEM_UNITS[number];

export interface CategoryRef {
  slug: string;
  name_ar: string;
}

export interface VoiceItem {
  label: string;
  quantity: number;
  unit: ItemUnit;
  unit_guessed: boolean;
  category: string;
}

export const FALLBACK_CATEGORY = "other";

function schema(categories: CategoryRef[]) {
  return {
    type: "object",
    properties: {
      items: {
        type: "array",
        items: {
          type: "object",
          properties: {
            label: { type: "string" },
            quantity: { type: "number" },
            unit: { type: "string", enum: [...ITEM_UNITS] },
            unit_guessed: { type: "boolean" },
            category: { type: "string", enum: categories.map((c) => c.slug) },
          },
          required: ["label", "quantity", "unit", "unit_guessed", "category"],
          additionalProperties: false,
        },
      },
    },
    required: ["items"],
    additionalProperties: false,
  };
}

const SYSTEM = `You turn a dictated grocery request into shopping list items for a Tunisian couple's app.
The text is a speech transcript in Tunisian Arabic (derja), often mixed with French words, sometimes with transcription mistakes.
Rules:
- One item per product. "label" is the product name only, short, written as the user said it (Arabic script for derja words, Latin script for French brand or product names). No quantity, no unit, no politeness words ("نحبك تشري لي", "jib", "زادة"...).
- "quantity" is a positive number. "نص" = 0.5, "ربع" = 0.25, "زوز" = 2. If no quantity is said, use 1.
- "unit": kg (كيلو), g (غرام), l (لتر), pack (باكو, علبة, paquet, bouteille pack), piece (كعبة, كعبات, حبة, حبات, or countable items).
  "5 كعبات طماطم" means 5 pieces. "كيلو دجاج" means 1 kg.
- If the unit was not said, choose the most likely unit for that product in Tunisia and set "unit_guessed" to true; otherwise false.
- "category" is one of the category slugs given below; use "${FALLBACK_CATEGORY}" when none fits.
- If the text contains no grocery item, return an empty list.`;

export async function extractItems(
  api: MessagesApi,
  transcript: string,
  categories: CategoryRef[],
): Promise<VoiceItem[]> {
  const categoryList = categories.map((c) => `${c.slug}: ${c.name_ar}`).join("\n");
  const response = await api.create({
    model: MODEL,
    max_tokens: 4000,
    betas: ["server-side-fallback-2026-07-01"],
    fallbacks: "default",
    system: SYSTEM,
    output_config: {
      effort: "low",
      format: { type: "json_schema", schema: schema(categories) },
    },
    messages: [{
      role: "user",
      content: `Categories:\n${categoryList}\n\nTranscript:\n<transcript>${transcript}</transcript>`,
    }],
  });
  if (response.stop_reason === "refusal" || response.stop_reason === "max_tokens") return [];
  const text = response.content
    .filter((b): b is Anthropic.Beta.Messages.BetaTextBlock => b.type === "text")
    .map((b) => b.text).join("");
  try {
    return cleanItems(JSON.parse(text), categories);
  } catch {
    return [];
  }
}

/** Revalide la sortie du modèle : quantités positives, unités et catégories connues. */
export function cleanItems(raw: unknown, categories: CategoryRef[]): VoiceItem[] {
  const list = (raw as { items?: unknown })?.items;
  if (!Array.isArray(list)) return [];
  const slugs = new Set(categories.map((c) => c.slug));
  const out: VoiceItem[] = [];
  for (const r of list.slice(0, 30)) {
    if (!r || typeof r !== "object") continue;
    const o = r as Record<string, unknown>;
    const label = typeof o.label === "string" ? o.label.replace(/\s+/g, " ").trim().slice(0, 200) : "";
    if (!label) continue;
    const quantity = typeof o.quantity === "number" && o.quantity > 0 && o.quantity < 10000
      ? Math.round(o.quantity * 1000) / 1000
      : 1;
    const known = ITEM_UNITS.find((u) => u === o.unit);
    out.push({
      label,
      quantity,
      unit: known ?? "piece",
      unit_guessed: known ? o.unit_guessed === true : true,
      category: typeof o.category === "string" && slugs.has(o.category) ? o.category : FALLBACK_CATEGORY,
    });
  }
  return out;
}
