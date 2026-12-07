// Point d'entrée de l'Edge Function account (Supabase, Deno).
// Utilise la clé de service fournie par Supabase ; aucun autre secret.

import { createClient } from "jsr:@supabase/supabase-js@2";
import { handleAccount } from "./handler.ts";

const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false, autoRefreshToken: false },
});
const BUCKET = "item-photos";
const WEEK = 7 * 24 * 3600;

Deno.serve((req) =>
  handleAccount(req, {
    async caller(token) {
      const { data, error } = await db.auth.getUser(token);
      return error || !data.user ? null : data.user.id;
    },
    async exportData(userId) {
      const { data, error } = await db.rpc("export_account", { p_user: userId });
      if (error) throw error;
      return data;
    },
    async signPhotos(paths) {
      const { data, error } = await db.storage.from(BUCKET).createSignedUrls(paths, WEEK);
      if (error) throw error;
      return Object.fromEntries((data ?? []).flatMap((d) => (d.path && d.signedUrl ? [[d.path, d.signedUrl] as const] : [])));
    },
    async deleteData(userId) {
      const { data, error } = await db.rpc("delete_account_data", { p_user: userId });
      if (error) throw error;
      return (data as string | null) ?? null;
    },
    async deletePhotos(householdId) {
      for (;;) {
        const { data, error } = await db.storage.from(BUCKET).list(householdId, { limit: 100 });
        if (error) throw error;
        if (!data?.length) return;
        const { error: rmError } = await db.storage.from(BUCKET).remove(data.map((f) => `${householdId}/${f.name}`));
        if (rmError) throw rmError;
      }
    },
    async deleteUser(userId) {
      const { error } = await db.auth.admin.deleteUser(userId);
      if (error) throw error;
    },
  })
);
