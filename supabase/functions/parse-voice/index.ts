// Point d'entrée de l'Edge Function parse-voice (Supabase, Deno).
// Secrets côté serveur : ANTHROPIC_API_KEY, et au moins un moteur de transcription :
// GOOGLE_SPEECH_API_KEY (+ GOOGLE_SPEECH_ENDPOINT optionnel) et/ou OPENAI_API_KEY (+ OPENAI_BASE_URL optionnel).

import { createClient } from "jsr:@supabase/supabase-js@2";
import { defaultMessagesApi } from "../_shared/claude.ts";
import { transcribersFromEnv } from "../_shared/transcribe.ts";
import { handleVoice } from "./handler.ts";

const url = Deno.env.get("SUPABASE_URL")!;
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const db = createClient(url, serviceKey, { auth: { persistSession: false, autoRefreshToken: false } });

const transcribers = transcribersFromEnv((k) => Deno.env.get(k));
const claude = Deno.env.get("ANTHROPIC_API_KEY") ? defaultMessagesApi() : null;

let categoriesCache: { slug: string; name_ar: string }[] | null = null;

Deno.serve((req) =>
  handleVoice(req, {
    async caller(token) {
      const { data, error } = await db.auth.getUser(token);
      return error || !data.user ? null : { userId: data.user.id };
    },
    async categories() {
      if (!categoriesCache) {
        const { data, error } = await db.from("categories").select("slug, name_ar").order("sort_order");
        if (error) throw error;
        categoriesCache = data;
      }
      return categoriesCache;
    },
    transcribers,
    claude,
  })
);
