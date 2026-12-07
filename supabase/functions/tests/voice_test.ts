import { assertEquals } from "jsr:@std/assert@1";
import { encodeBase64 } from "jsr:@std/encoding@1/base64";
import { handleVoice, type VoiceDeps } from "../parse-voice/handler.ts";
import type { MessagesApi } from "../_shared/claude.ts";
import { GoogleTranscriber, OpenAITranscriber, type Transcriber, wavDuration } from "../_shared/transcribe.ts";
import { claudeExtractor, cleanItems, extractorFromEnv, type Extractor, openAIExtractor, voiceLang } from "../_shared/voice.ts";

const CATEGORIES = [
  { slug: "fruits", name_ar: "غلة" },
  { slug: "legumes", name_ar: "خضرة" },
  { slug: "boucherie", name_ar: "جزار" },
  { slug: "other", name_ar: "حاجات أخرى" },
];

/** WAV PCM 16 bits mono 16 kHz de `seconds` secondes de silence. */
function wav(seconds: number): Uint8Array {
  const data = Math.round(seconds * 16000) * 2;
  const buf = new Uint8Array(44 + data);
  const v = new DataView(buf.buffer);
  const w = (o: number, s: string) => [...s].forEach((c, i) => (buf[o + i] = c.charCodeAt(0)));
  w(0, "RIFF");
  v.setUint32(4, 36 + data, true);
  w(8, "WAVE");
  w(12, "fmt ");
  v.setUint32(16, 16, true);
  v.setUint16(20, 1, true);
  v.setUint16(22, 1, true);
  v.setUint32(24, 16000, true);
  v.setUint32(28, 32000, true);
  v.setUint16(32, 2, true);
  v.setUint16(34, 16, true);
  w(36, "data");
  v.setUint32(40, data, true);
  return buf;
}

const F15 = {
  items: [
    { label: "طماطم", quantity: 5, unit: "kg", unit_guessed: false, category: "legumes" },
    { label: "دجاج", quantity: 1, unit: "kg", unit_guessed: false, category: "boucherie" },
  ],
};

function fakeClaude(output: unknown, stop = "end_turn") {
  const requests: Record<string, unknown>[] = [];
  const api: MessagesApi = {
    create(params) {
      requests.push(params as unknown as Record<string, unknown>);
      return Promise.resolve({
        content: [{ type: "text", text: JSON.stringify(output) }],
        stop_reason: stop,
      } as never);
    },
  };
  return { api, requests };
}

function fakeTranscriber(text: string): Transcriber & { calls: number } {
  const t = { calls: 0, transcribe: () => (t.calls++, Promise.resolve(text)) };
  return t;
}

function deps(over: Partial<VoiceDeps> = {}): VoiceDeps {
  return {
    caller: (token) => Promise.resolve(token === "good" ? { userId: "u1" } : null),
    categories: () => Promise.resolve(CATEGORIES),
    transcribers: { google: fakeTranscriber("نحبك تشري لي 5 كيلو طماطم و كيلو دجاج") },
    extract: claudeExtractor(fakeClaude(F15).api),
    ...over,
  };
}

function post(body: unknown, token = "good") {
  return new Request("http://local/parse-voice", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}` },
    body: JSON.stringify(body),
  });
}

Deno.test("F15 : dictée → transcription → articles", async () => {
  const claude = fakeClaude(F15);
  const res = await handleVoice(post({ audio: encodeBase64(wav(3)), engine: "google" }), deps({ extract: claudeExtractor(claude.api) }));
  assertEquals(res.status, 200);
  const body = await res.json();
  assertEquals(body.transcript, "نحبك تشري لي 5 كيلو طماطم و كيلو دجاج");
  assertEquals(body.engine, "google");
  assertEquals(body.items, F15.items);
  // Les catégories sont données au modèle, et la sortie est imposée par un schéma.
  const req = claude.requests[0] as { model: string; output_config: { format: { schema: unknown } }; messages: { content: string }[] };
  assertEquals(req.model, "claude-opus-5-5");
  const schemaText = JSON.stringify(req.output_config.format.schema);
  assertEquals(schemaText.includes('"boucherie"'), true);
  assertEquals(req.messages[0].content.includes("legumes: خضرة"), true);
});

Deno.test("moteur demandé, sinon le premier configuré", async () => {
  const google = fakeTranscriber("x"), openai = fakeTranscriber("كيلو دجاج");
  const d = deps({ transcribers: { google, openai } });
  const body = await (await handleVoice(post({ audio: encodeBase64(wav(2)), engine: "openai" }), d)).json();
  assertEquals(body.engine, "openai");
  assertEquals([google.calls, openai.calls], [0, 1]);

  const only = await (await handleVoice(post({ audio: encodeBase64(wav(2)), engine: "openai" }), deps())).json();
  assertEquals(only.engine, "google");
});

Deno.test("GET liste les moteurs configurés", async () => {
  const res = await handleVoice(
    new Request("http://local/parse-voice", { headers: { Authorization: "Bearer good" } }),
    deps({ transcribers: { openai: fakeTranscriber("") } }),
  );
  assertEquals(await res.json(), { engines: ["openai"] });
});

Deno.test("refus : sans utilisateur, audio trop long ou invalide, silence", async () => {
  assertEquals((await handleVoice(post({ text: "x" }, "bad"), deps())).status, 401);
  assertEquals((await handleVoice(post({ audio: encodeBase64(wav(40)) }), deps())).status, 400);
  assertEquals((await handleVoice(post({ audio: "pas du wav" }), deps())).status, 400);
  const silent = await handleVoice(post({ audio: encodeBase64(wav(2)) }), deps({ transcribers: { google: fakeTranscriber("") } }));
  assertEquals(silent.status, 422);
  assertEquals((await silent.json()).error, "nothing_heard");
  const none = await handleVoice(post({ audio: encodeBase64(wav(2)) }), deps({ transcribers: {} }));
  assertEquals((await none.json()).error, "voice_unavailable");
});

Deno.test("texte direct (essais)", async () => {
  const body = await (await handleVoice(post({ text: "  5 كيلو   طماطم " }), deps())).json();
  assertEquals(body.transcript, "5 كيلو طماطم");
  assertEquals(body.engine, null);
});

Deno.test("cleanItems : unité inconnue devinée, catégorie inconnue → other, quantité invalide → 1", () => {
  assertEquals(
    cleanItems({
      items: [
        { label: " خبز ", quantity: -2, unit: "baguette", unit_guessed: false, category: "boulangerie" },
        { label: "", quantity: 1, unit: "kg", unit_guessed: false, category: "fruits" },
        { label: "طماطم", quantity: 5, unit: "piece", unit_guessed: false, category: "legumes" },
      ],
    }, CATEGORIES),
    [
      { label: "خبز", quantity: 1, unit: "piece", unit_guessed: true, category: "other" },
      { label: "طماطم", quantity: 5, unit: "piece", unit_guessed: false, category: "legumes" },
    ],
  );
  assertEquals(cleanItems("x", CATEGORIES), []);
});

Deno.test("refus du modèle : aucun article", async () => {
  const body = await (await handleVoice(post({ text: "x" }), deps({ extract: claudeExtractor(fakeClaude({}, "refusal").api) }))).json();
  assertEquals(body.items, []);
});

Deno.test("wavDuration", () => {
  assertEquals(wavDuration(wav(1.5)), 1.5);
  assertEquals(wavDuration(new Uint8Array(10)), null);
});

Deno.test("Google : requête ar-TN + fr-FR au point d'accès UE", async () => {
  let url = "", sent: { config: { languageCode: string; alternativeLanguageCodes: string[] } } | null = null;
  const t = new GoogleTranscriber("k", undefined, ((u: string, init: RequestInit) => {
    url = u;
    sent = JSON.parse(String(init.body));
    return Promise.resolve(Response.json({ results: [{ alternatives: [{ transcript: "كيلو" }] }, { alternatives: [{ transcript: "دجاج" }] }] }));
  }) as typeof fetch);
  assertEquals(await t.transcribe(wav(1)), "كيلو دجاج");
  assertEquals(url.startsWith("https://eu-speech.googleapis.com/"), true);
  assertEquals(sent!.config.languageCode, "ar-TN");
  assertEquals(sent!.config.alternativeLanguageCodes, ["fr-FR", "en-US"]);
});

Deno.test("OpenAI : multipart avec gpt-4o-transcribe", async () => {
  let form: FormData | null = null;
  const t = new OpenAITranscriber("k", "https://eu.api.openai.com/v1", ((u: string, init: RequestInit) => {
    assertEquals(u, "https://eu.api.openai.com/v1/audio/transcriptions");
    form = init.body as FormData;
    return Promise.resolve(Response.json({ text: " 5 كيلو طماطم " }));
  }) as typeof fetch);
  assertEquals(await t.transcribe(wav(1)), "5 كيلو طماطم");
  assertEquals(form!.get("model"), "gpt-4o-transcribe");
});

/** Faux point d'accès OpenAI /chat/completions : `replies` est rejoué dans l'ordre. */
function fakeOpenAI(replies: Response[]) {
  const requests: { url: string; body: Record<string, unknown>; auth: string | null }[] = [];
  const fn = ((url: string, init: RequestInit) => {
    requests.push({
      url,
      body: JSON.parse(String(init.body)),
      auth: new Headers(init.headers).get("Authorization"),
    });
    return Promise.resolve(replies.shift() ?? Response.json({}, { status: 500 }));
  }) as typeof fetch;
  return { fn, requests };
}

const completion = (content: string | null, finish = "stop") =>
  Response.json({ choices: [{ finish_reason: finish, message: { content } }] });

Deno.test("OpenAI extraction : schéma strict, catégories données, articles revalidés", async () => {
  const net = fakeOpenAI([completion(JSON.stringify(F15))]);
  const extract = openAIExtractor("k", undefined, ["m1"], net.fn);
  assertEquals(await extract("5 كيلو طماطم و كيلو دجاج", CATEGORIES), F15.items);
  const req = net.requests[0];
  assertEquals(req.url, "https://api.openai.com/v1/chat/completions");
  assertEquals(req.auth, "Bearer k");
  assertEquals(req.body.model, "m1");
  const format = req.body.response_format as { type: string; json_schema: { strict: boolean; schema: unknown } };
  assertEquals(format.type, "json_schema");
  assertEquals(format.json_schema.strict, true);
  assertEquals(JSON.stringify(format.json_schema.schema).includes('"boucherie"'), true);
  const messages = req.body.messages as { role: string; content: string }[];
  assertEquals(messages[1].content.includes("legumes: خضرة"), true);
});

Deno.test("OpenAI extraction : modèle introuvable → modèle suivant ; autre erreur → échec", async () => {
  const net = fakeOpenAI([
    Response.json({ error: { code: "model_not_found" } }, { status: 404 }),
    completion(JSON.stringify(F15)),
  ]);
  assertEquals(await openAIExtractor("k", undefined, ["old", "new"], net.fn)("x", CATEGORIES), F15.items);
  assertEquals(net.requests.map((r) => r.body.model), ["old", "new"]);

  const quota = fakeOpenAI([Response.json({ error: { code: "insufficient_quota" } }, { status: 429 })]);
  let failed = false;
  try {
    await openAIExtractor("k", undefined, ["a", "b"], quota.fn)("x", CATEGORIES);
  } catch {
    failed = true;
  }
  assertEquals([failed, quota.requests.length], [true, 1]);
});

Deno.test("OpenAI extraction : refus ou réponse coupée → aucun article", async () => {
  assertEquals(await openAIExtractor("k", undefined, ["m"], fakeOpenAI([completion(null)]).fn)("x", CATEGORIES), []);
  assertEquals(
    await openAIExtractor("k", undefined, ["m"], fakeOpenAI([completion('{"items": [', "length")]).fn)("x", CATEGORIES),
    [],
  );
});

Deno.test("choix du moteur de compréhension selon les secrets", async () => {
  const env = (vars: Record<string, string>) => (k: string) => vars[k];
  const claude = fakeClaude(F15);
  const net = fakeOpenAI([completion(JSON.stringify(F15)), completion(JSON.stringify(F15))]);

  // OpenAI d'abord quand sa clé existe, même si celle d'Anthropic est là.
  const both = extractorFromEnv(env({ OPENAI_API_KEY: "o", ANTHROPIC_API_KEY: "a" }), () => claude.api, net.fn);
  await both!("x", CATEGORIES);
  assertEquals([net.requests.length, claude.requests.length], [1, 0]);

  // VOICE_EXTRACTOR=claude force Claude.
  const forced = extractorFromEnv(env({ OPENAI_API_KEY: "o", ANTHROPIC_API_KEY: "a", VOICE_EXTRACTOR: "claude" }), () => claude.api, net.fn);
  await forced!("x", CATEGORIES);
  assertEquals(claude.requests.length, 1);

  // OPENAI_EXTRACT_MODEL passe en tête de liste.
  const custom = extractorFromEnv(env({ OPENAI_API_KEY: "o", OPENAI_EXTRACT_MODEL: "mon-modele" }), () => claude.api, net.fn);
  await custom!("x", CATEGORIES);
  assertEquals(net.requests[1].body.model, "mon-modele");

  assertEquals(extractorFromEnv(env({}), () => claude.api, net.fn), null);
});

Deno.test("langue de l'appli : transmise au moteur, ar par défaut ou si inconnue", async () => {
  const langs: (string | undefined)[] = [];
  const extract: Extractor = (_t, _c, lang) => (langs.push(lang), Promise.resolve([]));
  await handleVoice(post({ text: "un kilo de poulet", lang: "fr" }), deps({ extract }));
  await handleVoice(post({ text: "chicken", lang: "en" }), deps({ extract }));
  await handleVoice(post({ text: "دجاج" }), deps({ extract }));
  await handleVoice(post({ text: "x", lang: "de" }), deps({ extract }));
  assertEquals(langs, ["fr", "en", "ar", "ar"]);
  assertEquals([voiceLang("fr"), voiceLang(undefined), voiceLang(3)], ["fr", "ar", "ar"]);
});

Deno.test("consigne : articles écrits dans la langue de l'appli, dictée multilingue acceptée", async () => {
  for (const [lang, word] of [["ar", "Arabic script"], ["fr", "in French"], ["en", "in English"]] as const) {
    const net = fakeOpenAI([completion(JSON.stringify(F15))]);
    await openAIExtractor("k", undefined, ["m"], net.fn)("x", CATEGORIES, lang);
    const system = (net.requests[0].body.messages as { content: string }[])[0].content;
    assertEquals(system.includes(word), true);
    assertEquals(system.includes("Tunisian Arabic (derja), French, English"), true);
  }
  const claude = fakeClaude(F15);
  await claudeExtractor(claude.api)("x", CATEGORIES, "en");
  assertEquals(String(claude.requests[0].system).includes("in English"), true);
});
