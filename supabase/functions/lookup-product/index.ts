// Point d'entrée de l'Edge Function lookup-product (Supabase, Deno).
// Secrets côté serveur : ANTHROPIC_API_KEY (optionnel : sans lui, seul Open Food Facts répond).

import { defaultMessagesApi } from "../_shared/claude.ts";
import { SupabaseProductStore } from "../_shared/store.ts";
import { handle } from "./handler.ts";

const store = SupabaseProductStore.fromEnv();
const claude = Deno.env.get("ANTHROPIC_API_KEY") ? defaultMessagesApi() : null;

Deno.serve((req) => handle(req, { store, claude, fetch }));
