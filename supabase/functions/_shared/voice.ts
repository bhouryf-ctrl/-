// Extraction des articles d'une phrase dictée (F15), avec une sortie JSON imposée.
// La dictée peut mêler tunisien, français et anglais ; les articles sont écrits dans la langue de l'appli.
// Deux moteurs interchangeables : OpenAI (par défaut quand OPENAI_API_KEY existe) ou Claude.

import type Anthropic from "npm:@anthropic-ai/sdk@1.17.0";
import { type MessagesApi, MODEL } from "./claude.ts";
import type { Fetch } from "./off.ts";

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

/** Langues de l'application : les articles sont écrits dans celle de la personne qui dicte. */
export const VOICE_LANGS = ["ar", "fr", "en"] as const;
export type VoiceLang = typeof VOICE_LANGS[number];

export function voiceLang(raw: unknown): VoiceLang {
  return VOICE_LANGS.find((l) => l === raw) ?? "ar";
}

const LABEL_RULE: Record<VoiceLang, string> = {
  ar: `Write every "label" in Tunisian Arabic (derja) using Arabic script, the everyday word a Tunisian would use (e.g. "lait" -> "حليب", "tomates" -> "طماطم", "chicken" -> "دجاج"). Keep brand names as they are (e.g. "Délice", "Safia").`,
  fr: `Write every "label" in French, the everyday word (e.g. "طماطم" -> "tomates", "حليب" -> "lait", "chicken" -> "poulet"). Keep brand names as they are.`,
  en: `Write every "label" in English, the everyday word (e.g. "طماطم" -> "tomatoes", "lait" -> "milk", "دجاج" -> "chicken"). Keep brand names as they are.`,
};

function systemPrompt(lang: VoiceLang): string {
  return `You turn a dictated grocery request into shopping list items for a Tunisian couple's app.
The text is a speech transcript. The person may speak Tunisian Arabic (derja), French, English, or mix them in one sentence; there may be transcription mistakes.
Rules:
- One item per product. "label" is the product name only, short. No quantity, no unit, no politeness words ("نحبك تشري لي", "jib", "زادة", "s'il te plaît", "please", "achète", "buy"...).
- ${LABEL_RULE[lang]}
- "quantity" is a positive number. "نص", "demi", "half" = 0.5, "ربع", "quart", "quarter" = 0.25, "زوز" = 2. If no quantity is said, use 1.
- "unit": kg (كيلو, kilo), g (غرام, grammes, grams), l (لتر, litre, liter), pack (باكو, علبة, paquet, boîte, pack, box), piece (كعبة, كعبات, حبة, حبات, pièce, piece, or countable items).
  "5 كعبات طماطم" means 5 pieces. "كيلو دجاج" or "un kilo de poulet" means 1 kg.
- If the unit was not said, choose the most likely unit for that product in Tunisia and set "unit_guessed" to true; otherwise false.
- "category" is one of the category slugs given below; use "${FALLBACK_CATEGORY}" when none fits.
- If the text contains no grocery item, return an empty list.`;
}

/** Transforme une transcription en articles ; lève une erreur si le moteur échoue. */
export type Extractor = (
  transcript: string,
  categories: CategoryRef[],
  lang?: VoiceLang,
) => Promise<VoiceItem[]>;

function userMessage(transcript: string, categories: CategoryRef[]): string {
  const categoryList = categories.map((c) => `${c.slug}: ${c.name_ar}`).join("\n");
  return `Categories:\n${categoryList}\n\nTranscript:\n<transcript>${transcript}</transcript>`;
}

export function claudeExtractor(api: MessagesApi): Extractor {
  return (transcript, categories, lang) => extractItems(api, transcript, categories, lang);
}

export async function extractItems(
  api: MessagesApi,
  transcript: string,
  categories: CategoryRef[],
  lang: VoiceLang = "ar",
): Promise<VoiceItem[]> {
  const response = await api.create({
    model: MODEL,
    max_tokens: 4000,
    betas: ["server-side-fallback-2026-07-01"],
    fallbacks: "default",
    system: systemPrompt(lang),
    output_config: {
      effort: "low",
      format: { type: "json_schema", schema: schema(categories) },
    },
    messages: [{ role: "user", content: userMessage(transcript, categories) }],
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

/**
 * Modèles OpenAI essayés dans l'ordre : si l'un n'existe plus (404), on passe au suivant.
 * OPENAI_EXTRACT_MODEL permet d'en imposer un autre sans redéployer.
 */
export const OPENAI_EXTRACT_MODELS = ["gpt-5.4-mini", "gpt-4o-mini"];

function modelUnavailable(status: number, body: string): boolean {
  return status === 404 || (status === 400 && /model_not_found|"param":\s*"model"/.test(body));
}

export function openAIExtractor(
  apiKey: string,
  baseUrl = "https://api.openai.com/v1",
  models: string[] = OPENAI_EXTRACT_MODELS,
  fetchFn: Fetch = fetch,
): Extractor {
  return async (transcript, categories, lang = "ar") => {
    let lastError = "openai_extract_no_model";
    for (const model of models) {
      const res = await fetchFn(`${baseUrl}/chat/completions`, {
        method: "POST",
        headers: { Authorization: `Bearer ${apiKey}`, "Content-Type": "application/json" },
        signal: AbortSignal.timeout(30000),
        body: JSON.stringify({
          model,
          messages: [
            { role: "system", content: systemPrompt(lang) },
            { role: "user", content: userMessage(transcript, categories) },
          ],
          response_format: {
            type: "json_schema",
            json_schema: { name: "shopping_items", strict: true, schema: schema(categories) },
          },
        }),
      });
      if (!res.ok) {
        const text = await res.text();
        lastError = `openai_extract_${res.status} (${model}): ${text.slice(0, 300)}`;
        if (modelUnavailable(res.status, text)) continue;
        throw new Error(lastError);
      }
      const body = await res.json() as {
        choices?: { finish_reason?: string; message?: { content?: string | null } }[];
      };
      const choice = body.choices?.[0];
      // Refus (content vide) ou réponse coupée : aucun article.
      if (!choice?.message?.content || choice.finish_reason === "length") return [];
      try {
        return cleanItems(JSON.parse(choice.message.content), categories);
      } catch {
        return [];
      }
    }
    throw new Error(lastError);
  };
}

/**
 * Choix du moteur : VOICE_EXTRACTOR=openai|claude s'il est défini,
 * sinon OpenAI si OPENAI_API_KEY existe, sinon Claude si ANTHROPIC_API_KEY existe.
 */
export function extractorFromEnv(
  get: (k: string) => string | undefined,
  claude: () => MessagesApi,
  fetchFn: Fetch = fetch,
): Extractor | null {
  const wanted = get("VOICE_EXTRACTOR")?.trim().toLowerCase();
  const openaiKey = get("OPENAI_API_KEY");
  const useOpenAI = wanted ? wanted === "openai" : Boolean(openaiKey);
  if (useOpenAI && openaiKey) {
    const forced = get("OPENAI_EXTRACT_MODEL")?.trim();
    const models = forced ? [forced, ...OPENAI_EXTRACT_MODELS.filter((m) => m !== forced)] : OPENAI_EXTRACT_MODELS;
    return openAIExtractor(openaiKey, get("OPENAI_BASE_URL") || undefined, models, fetchFn);
  }
  if (get("ANTHROPIC_API_KEY")) return claudeExtractor(claude());
  return null;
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
