// Point d'entrée de l'Edge Function notify (Supabase, Deno).
// Secrets : FCM_SERVICE_ACCOUNT (JSON du compte de service Firebase) et
// NOTIFY_WEBHOOK_SECRET (repris dans l'en-tête x-notify-secret du Database Webhook).
// Déployer avec : supabase functions deploy notify --no-verify-jwt

import { createClient } from "jsr:@supabase/supabase-js@2";
import { FcmSender, parseServiceAccount } from "../_shared/fcm.ts";
import { handleNotify, type NotificationEvent } from "./handler.ts";

const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false, autoRefreshToken: false },
});
const sa = parseServiceAccount(Deno.env.get("FCM_SERVICE_ACCOUNT"));
const sender = sa ? new FcmSender(sa) : null;

Deno.serve((req) =>
  handleNotify(req, {
    secret: Deno.env.get("NOTIFY_WEBHOOK_SECRET"),
    sender,
    store: {
      async claim(id) {
        const { data, error } = await db.from("notification_events")
          .update({ sent_at: new Date().toISOString() })
          .eq("id", id).is("sent_at", null)
          .select("id, kind, list_id, item_id, substitution_id, actor_id, recipients, sent_at")
          .maybeSingle();
        if (error) throw error;
        return data as NotificationEvent | null;
      },
      async context(e) {
        const [actor, list, item, sub] = await Promise.all([
          e.actor_id ? db.from("profiles").select("display_name").eq("id", e.actor_id).maybeSingle() : null,
          e.list_id ? db.from("shopping_lists").select("title").eq("id", e.list_id).maybeSingle() : null,
          e.item_id ? db.from("list_items").select("label").eq("id", e.item_id).maybeSingle() : null,
          e.substitution_id
            ? db.from("substitutions").select("proposed_label").eq("id", e.substitution_id).maybeSingle()
            : null,
        ]);
        return {
          actorName: actor?.data?.display_name ?? null,
          listTitle: list?.data?.title ?? null,
          itemLabel: item?.data?.label ?? null,
          proposal: sub?.data?.proposed_label ?? null,
        };
      },
      async tokens(ids) {
        if (ids.length === 0) return [];
        const { data, error } = await db.from("profiles").select("id, push_token").in("id", ids)
          .not("push_token", "is", null);
        if (error) throw error;
        return (data ?? []).map((r) => ({ userId: r.id as string, token: r.push_token as string }));
      },
      async clearToken(userId, token) {
        await db.from("profiles").update({ push_token: null }).eq("id", userId).eq("push_token", token);
      },
    },
  })
);
