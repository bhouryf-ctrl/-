import { assert, assertEquals } from "jsr:@std/assert@1";
import { FcmSender, parseServiceAccount, type PushMessage, type SendResult, signedAssertion } from "../_shared/fcm.ts";
import { pushText } from "../_shared/push_texts.ts";
import { composeMessage, handleNotify, type NotificationEvent, type NotifyStore } from "../notify/handler.ts";

const event = (over: Partial<NotificationEvent> = {}): NotificationEvent => ({
  id: "e1", kind: "substitution_requested", list_id: "l1", item_id: "i1", substitution_id: "s1",
  actor_id: "u2", recipients: ["u1"], sent_at: null, ...over,
});

class MemStore implements NotifyStore {
  events = new Map<string, NotificationEvent>();
  tokenRows = [{ userId: "u1", token: "tok-ok" }, { userId: "u1", token: "tok-dead" }];
  cleared: string[] = [];
  async claim(id: string) {
    const e = this.events.get(id);
    if (!e || e.sent_at) return null;
    e.sent_at = "now";
    return e;
  }
  async context() {
    return { actorName: "Amel", listTitle: "قضية السبت", itemLabel: "ماء", proposal: "Safia 0.5 l" };
  }
  async tokens(ids: string[]) {
    return this.tokenRows.filter((t) => ids.includes(t.userId));
  }
  async clearToken(_u: string, token: string) {
    this.cleared.push(token);
  }
}

class FakeSender {
  sent: PushMessage[] = [];
  async send(m: PushMessage): Promise<SendResult> {
    this.sent.push(m);
    return m.token === "tok-dead" ? "invalid_token" : "ok";
  }
}

const post = (body: unknown, secret = "s3cret") =>
  new Request("http://x/notify", {
    method: "POST",
    headers: { "x-notify-secret": secret, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

Deno.test("notify : secret obligatoire", async () => {
  const store = new MemStore();
  const res = await handleNotify(post({ record: { id: "e1" } }, "faux"), { store, sender: new FakeSender(), secret: "s3cret" });
  assertEquals(res.status, 401);
  const res2 = await handleNotify(post({ record: { id: "e1" } }), { store, sender: new FakeSender(), secret: undefined });
  assertEquals(res2.status, 401);
});

Deno.test("notify : envoie une fois, oublie les jetons morts", async () => {
  const store = new MemStore();
  store.events.set("e1", event());
  const sender = new FakeSender();
  const deps = { store, sender, secret: "s3cret" };
  const res = await handleNotify(post({ type: "INSERT", record: { id: "e1", kind: "list_sent" } }), deps);
  assertEquals(await res.json(), { sent: 1 });
  assertEquals(sender.sent.length, 2);
  assertEquals(sender.sent[0].title, "تحب بديل؟");
  assertEquals(sender.sent[0].body, "ما فماش ماء. نجيبو Safia 0.5 l؟");
  assertEquals(sender.sent[0].data, { kind: "substitution_requested", list_id: "l1", item_id: "i1", substitution_id: "s1" });
  assertEquals(store.cleared, ["tok-dead"]);
  // Deuxième appel du webhook (rejoué) : rien ne repart.
  const again = await handleNotify(post({ record: { id: "e1" } }), deps);
  assertEquals((await again.json()).skipped, true);
  assertEquals(sender.sent.length, 2);
});

Deno.test("notify : sans Firebase configuré → 503", async () => {
  const res = await handleNotify(post({ record: { id: "e1" } }), { store: new MemStore(), sender: null, secret: "s3cret" });
  assertEquals(res.status, 503);
});

Deno.test("textes : chaque événement en derja, nom par défaut", () => {
  const ctx = { actorName: null, listTitle: "قضية السبت", itemLabel: null, proposal: null };
  assertEquals(composeMessage(event({ kind: "list_sent" }), ctx).body, `قضية السبت — من عند ${pushText("pushSomeone")}`);
  assertEquals(composeMessage(event({ kind: "shopping_started" }), { ...ctx, actorName: "Amel" }).body,
    "Amel في الحانوت توّا: قضية السبت");
  assertEquals(composeMessage(event({ kind: "shopping_done" }), ctx).title, "القضية كملت");
});

// Clé RSA de test générée à la volée (jamais une vraie clé).
async function testAccount() {
  const kp = await crypto.subtle.generateKey(
    { name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" },
    true, ["sign", "verify"],
  );
  const der = new Uint8Array(await crypto.subtle.exportKey("pkcs8", kp.privateKey));
  const b64 = btoa(String.fromCharCode(...der)).replace(/(.{64})/g, "$1\n");
  const pem = `-----BEGIN PRIVATE KEY-----\n${b64}\n-----END PRIVATE KEY-----\n`;
  return { kp, sa: parseServiceAccount(JSON.stringify({ project_id: "p", client_email: "svc@p.iam", private_key: pem }))! };
}

Deno.test("fcm : assertion RS256 vérifiable", async () => {
  const { kp, sa } = await testAccount();
  const jwt = await signedAssertion(sa, 1000);
  const [h, c, s] = jwt.split(".");
  const dec = (x: string) => Uint8Array.from(atob(x.replace(/-/g, "+").replace(/_/g, "/")), (ch) => ch.charCodeAt(0));
  const claims = JSON.parse(new TextDecoder().decode(dec(c)));
  assertEquals(claims.scope, "https://www.googleapis.com/auth/firebase.messaging");
  assertEquals(claims.exp - claims.iat, 3600);
  assert(await crypto.subtle.verify("RSASSA-PKCS1-v1_5", kp.publicKey, dec(s), new TextEncoder().encode(`${h}.${c}`)));
});

Deno.test("fcm : jeton OAuth réutilisé, jeton d'appareil invalide détecté", async () => {
  const { sa } = await testAccount();
  const calls: string[] = [];
  const fakeFetch = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = String(input);
    calls.push(url);
    if (url.includes("oauth2")) return new Response(JSON.stringify({ access_token: "at", expires_in: 3600 }));
    const body = JSON.parse(String(init?.body));
    assertEquals(new Headers(init?.headers).get("Authorization"), "Bearer at");
    if (body.message.token === "dead") {
      return new Response(JSON.stringify({ error: { status: "NOT_FOUND", details: [{ errorCode: "UNREGISTERED" }] } }), { status: 404 });
    }
    if (body.message.token === "busy") return new Response("{}", { status: 503 });
    return new Response("{}");
  }) as typeof fetch;
  const fcm = new FcmSender(sa, fakeFetch);
  const m = { title: "t", body: "b", data: {} };
  assertEquals(await fcm.send({ ...m, token: "ok" }), "ok");
  assertEquals(await fcm.send({ ...m, token: "dead" }), "invalid_token");
  assertEquals(await fcm.send({ ...m, token: "busy" }), "failed");
  assertEquals(calls.filter((u) => u.includes("oauth2")).length, 1);
  assert(calls[1].endsWith("/v1/projects/p/messages:send"));
});

Deno.test("fcm : secret mal collé ignoré", () => {
  assertEquals(parseServiceAccount("pas du json"), null);
  assertEquals(parseServiceAccount(JSON.stringify({ project_id: "p" })), null);
  assertEquals(parseServiceAccount(undefined), null);
});
