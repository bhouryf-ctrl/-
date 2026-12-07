// Transcription interchangeable (SPEC : interface SpeechToText côté serveur).
// Deux moteurs à comparer sur le tunisien, le français et l'anglais (souvent mêlés) : Google (région UE) et OpenAI.

import type { Fetch } from "./off.ts";
import { encodeBase64 } from "jsr:@std/encoding@1/base64";

export const ENGINES = ["google", "openai"] as const;
export type Engine = typeof ENGINES[number];

export interface Transcriber {
  transcribe(wav: Uint8Array): Promise<string>;
}

/** Mots que les moteurs doivent bien reconnaître (unités et formules courantes). */
const HINTS = ["كيلو", "كعبات", "حبات", "باكو", "لتر", "غرام", "نص كيلو", "نحبك تشري لي", "طماطم", "دجاج"];

export class GoogleTranscriber implements Transcriber {
  constructor(
    private readonly apiKey: string,
    // Point d'accès régional UE ; modifiable par la variable GOOGLE_SPEECH_ENDPOINT.
    private readonly endpoint = "https://eu-speech.googleapis.com/v1p1beta1/speech:recognize",
    private readonly fetchFn: Fetch = fetch,
  ) {}

  async transcribe(wav: Uint8Array): Promise<string> {
    const res = await this.fetchFn(`${this.endpoint}?key=${encodeURIComponent(this.apiKey)}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      signal: AbortSignal.timeout(30000),
      body: JSON.stringify({
        config: {
          encoding: "LINEAR16",
          sampleRateHertz: 16000,
          languageCode: "ar-TN",
          alternativeLanguageCodes: ["fr-FR", "en-US"],
          enableAutomaticPunctuation: false,
          speechContexts: [{ phrases: HINTS }],
        },
        audio: { content: encodeBase64(wav) },
      }),
    });
    if (!res.ok) throw new Error(`google_stt_${res.status}`);
    const body = await res.json() as { results?: { alternatives?: { transcript?: string }[] }[] };
    return (body.results ?? [])
      .map((r) => r.alternatives?.[0]?.transcript ?? "")
      .join(" ").replace(/\s+/g, " ").trim();
  }
}

export class OpenAITranscriber implements Transcriber {
  constructor(
    private readonly apiKey: string,
    // Avec la résidence des données UE d'OpenAI : https://eu.api.openai.com/v1 (OPENAI_BASE_URL).
    private readonly baseUrl = "https://api.openai.com/v1",
    private readonly fetchFn: Fetch = fetch,
  ) {}

  async transcribe(wav: Uint8Array): Promise<string> {
    const form = new FormData();
    form.append("file", new Blob([new Uint8Array(wav)], { type: "audio/wav" }), "voice.wav");
    form.append("model", "gpt-4o-transcribe");
    form.append(
      "prompt",
      `Liste de courses dictée en dialecte tunisien (derja), en français ou en anglais, parfois mélangés. ${HINTS.join(" ")}`,
    );
    const res = await this.fetchFn(`${this.baseUrl}/audio/transcriptions`, {
      method: "POST",
      headers: { Authorization: `Bearer ${this.apiKey}` },
      signal: AbortSignal.timeout(30000),
      body: form,
    });
    if (!res.ok) throw new Error(`openai_stt_${res.status}`);
    const body = await res.json() as { text?: string };
    return (body.text ?? "").replace(/\s+/g, " ").trim();
  }
}

/** Moteurs configurés (clé présente), dans l'ordre de préférence. */
export function transcribersFromEnv(get: (k: string) => string | undefined): Partial<Record<Engine, Transcriber>> {
  const out: Partial<Record<Engine, Transcriber>> = {};
  const google = get("GOOGLE_SPEECH_API_KEY");
  if (google) out.google = new GoogleTranscriber(google, get("GOOGLE_SPEECH_ENDPOINT") || undefined);
  const openai = get("OPENAI_API_KEY");
  if (openai) out.openai = new OpenAITranscriber(openai, get("OPENAI_BASE_URL") || undefined);
  return out;
}

/** Vérifie un WAV PCM 16 bits mono 16 kHz et renvoie sa durée en secondes ; null s'il est invalide. */
export function wavDuration(wav: Uint8Array): number | null {
  if (wav.length < 44) return null;
  const ascii = (o: number, n: number) => String.fromCharCode(...wav.subarray(o, o + n));
  if (ascii(0, 4) !== "RIFF" || ascii(8, 4) !== "WAVE" || ascii(12, 4) !== "fmt ") return null;
  const view = new DataView(wav.buffer, wav.byteOffset, wav.byteLength);
  const format = view.getUint16(20, true);
  const channels = view.getUint16(22, true);
  const rate = view.getUint32(24, true);
  const bits = view.getUint16(34, true);
  if (format !== 1 || channels !== 1 || rate !== 16000 || bits !== 16) return null;
  return (wav.length - 44) / (rate * 2);
}
