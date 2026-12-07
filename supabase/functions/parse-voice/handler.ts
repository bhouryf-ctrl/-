// parse-voice : transcrit une dictée (30 s max) puis en extrait les articles (F15).
//
// Requête POST (JSON), avec le jeton de l'utilisateur dans Authorization :
//   { "audio": "<WAV PCM 16 bits mono 16 kHz en base64>", "engine": "google" | "openai", "lang": "ar" | "fr" | "en" }
//   { "text": "...", "lang": "fr" }   (texte déjà transcrit : sert aux essais)
// « lang » = langue de l'application (ar par défaut) : les articles sont écrits dans cette langue.
// Réponse : { "transcript": "...", "engine": "google", "items": [ {label, quantity, unit, unit_guessed, category} ] }
// GET : { "engines": ["google", "openai"] } — moteurs configurés.

import { decodeBase64 } from "jsr:@std/encoding@1/base64";
import { type Engine, ENGINES, type Transcriber, wavDuration } from "../_shared/transcribe.ts";
import { type CategoryRef, type Extractor, voiceLang } from "../_shared/voice.ts";

export interface VoiceDeps {
  caller(token: string): Promise<{ userId: string } | null>;
  categories(): Promise<CategoryRef[]>;
  transcribers: Partial<Record<Engine, Transcriber>>;
  /** Compréhension de la liste (OpenAI ou Claude) ; null si aucune clé n'est configurée. */
  extract: Extractor | null;
}

const MAX_SECONDS = 31; // 30 s + marge
const MAX_BASE64 = 1_400_000;

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...CORS, "Content-Type": "application/json" } });
}

export async function handleVoice(req: Request, deps: VoiceDeps): Promise<Response> {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });

  const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  if (!token || !(await deps.caller(token))) return json({ error: "unauthorized" }, 401);

  const engines = ENGINES.filter((e) => deps.transcribers[e]);
  if (req.method === "GET") return json({ engines });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  if (!deps.extract) return json({ error: "voice_unavailable" }, 503);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }

  let transcript: string;
  let engine: Engine | null = null;
  if (typeof body.text === "string") {
    transcript = body.text.replace(/\s+/g, " ").trim().slice(0, 1000);
  } else {
    if (typeof body.audio !== "string" || body.audio.length > MAX_BASE64) return json({ error: "bad_audio" }, 400);
    let wav: Uint8Array;
    try {
      wav = decodeBase64(body.audio);
    } catch {
      return json({ error: "bad_audio" }, 400);
    }
    const seconds = wavDuration(wav);
    if (seconds == null || seconds > MAX_SECONDS) return json({ error: "bad_audio" }, 400);
    if (seconds < 0.3) return json({ error: "nothing_heard" }, 422);

    // Moteur demandé s'il est configuré, sinon le premier disponible.
    engine = engines.find((e) => e === body.engine) ?? engines[0] ?? null;
    if (!engine) return json({ error: "voice_unavailable" }, 503);
    try {
      transcript = await deps.transcribers[engine]!.transcribe(wav);
    } catch (e) {
      console.error("transcription failed", engine, e);
      return json({ error: "transcription_failed" }, 502);
    }
  }
  if (!transcript) return json({ error: "nothing_heard", engine }, 422);

  try {
    const items = await deps.extract(transcript, await deps.categories(), voiceLang(body.lang));
    return json({ transcript, engine, items });
  } catch (e) {
    console.error("extraction failed", e);
    return json({ error: "extraction_failed", transcript, engine }, 502);
  }
}
