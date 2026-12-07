// Edge Function notify : appelée par un Database Webhook à chaque nouvelle
// ligne de notification_events. Elle relit l'événement avec la clé de service
// (le corps reçu ne sert qu'à connaître son id), l'envoie aux destinataires
// et le marque envoyé : un même événement ne part qu'une fois.

import type { PushSender } from "../_shared/fcm.ts";
import { pushText } from "../_shared/push_texts.ts";

export type EventKind = "list_sent" | "shopping_started" | "substitution_requested" | "shopping_done";

export interface NotificationEvent {
  id: string;
  kind: EventKind;
  list_id: string | null;
  item_id: string | null;
  substitution_id: string | null;
  actor_id: string | null;
  recipients: string[];
  sent_at: string | null;
}

export interface EventContext {
  actorName: string | null;
  listTitle: string | null;
  itemLabel: string | null;
  proposal: string | null;
}

export interface NotifyStore {
  /** Réserve l'événement (sent_at posé) et le renvoie ; null s'il est inconnu ou déjà parti. */
  claim(id: string): Promise<NotificationEvent | null>;
  context(e: NotificationEvent): Promise<EventContext>;
  tokens(userIds: string[]): Promise<{ userId: string; token: string }[]>;
  clearToken(userId: string, token: string): Promise<void>;
}

export interface NotifyDeps {
  store: NotifyStore;
  sender: PushSender | null;
  /** Secret partagé avec le Database Webhook (en-tête x-notify-secret). */
  secret: string | undefined;
}

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

export function composeMessage(e: NotificationEvent, c: EventContext): { title: string; body: string } {
  const name = c.actorName?.trim() || pushText("pushSomeone");
  const title = c.listTitle ?? "";
  switch (e.kind) {
    case "list_sent":
      return { title: pushText("pushListSentTitle"), body: pushText("pushListSentBody", { title, name }) };
    case "shopping_started":
      return { title: pushText("pushShoppingStartedTitle"), body: pushText("pushShoppingStartedBody", { title, name }) };
    case "substitution_requested":
      return {
        title: pushText("pushSubstitutionTitle"),
        body: pushText("pushSubstitutionBody", { item: c.itemLabel ?? "", proposal: c.proposal ?? "" }),
      };
    case "shopping_done":
      return { title: pushText("pushShoppingDoneTitle"), body: pushText("pushShoppingDoneBody", { title }) };
  }
}

/** Données lues par l'application pour ouvrir le bon écran. */
export function messageData(e: NotificationEvent): Record<string, string> {
  const data: Record<string, string> = { kind: e.kind };
  if (e.list_id) data.list_id = e.list_id;
  if (e.item_id) data.item_id = e.item_id;
  if (e.substitution_id) data.substitution_id = e.substitution_id;
  return data;
}

export async function handleNotify(req: Request, deps: NotifyDeps): Promise<Response> {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!deps.secret || req.headers.get("x-notify-secret") !== deps.secret) {
    return json(401, { error: "unauthorized" });
  }
  let id: unknown;
  try {
    const body = await req.json();
    id = body?.record?.id ?? body?.id;
  } catch {
    return json(400, { error: "bad_request" });
  }
  if (typeof id !== "string") return json(400, { error: "bad_request" });
  if (!deps.sender) return json(503, { error: "push_unavailable" });

  const event = await deps.store.claim(id);
  if (!event) return json(200, { sent: 0, skipped: true });

  const { title, body } = composeMessage(event, await deps.store.context(event));
  const data = messageData(event);
  let sent = 0;
  for (const { userId, token } of await deps.store.tokens(event.recipients)) {
    const result = await deps.sender.send({ token, title, body, data });
    if (result === "ok") sent++;
    if (result === "invalid_token") await deps.store.clearToken(userId, token);
  }
  return json(200, { sent });
}
