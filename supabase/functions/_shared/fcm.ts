// Envoi par Firebase Cloud Messaging (API HTTP v1), avec un compte de service
// Google stocké en secret Supabase (FCM_SERVICE_ACCOUNT, le JSON complet).

import { encodeBase64Url } from "jsr:@std/encoding@1/base64url";

export interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
  token_uri?: string;
}

export interface PushMessage {
  token: string;
  title: string;
  body: string;
  data: Record<string, string>;
}

/** ok : livré ; invalid_token : jeton à oublier ; failed : erreur passagère. */
export type SendResult = "ok" | "invalid_token" | "failed";

export interface PushSender {
  send(message: PushMessage): Promise<SendResult>;
}

type FetchFn = typeof fetch;

const SCOPE = "https://www.googleapis.com/auth/firebase.messaging";

export function parseServiceAccount(raw: string | undefined): ServiceAccount | null {
  if (!raw) return null;
  try {
    const sa = JSON.parse(raw);
    if (typeof sa.project_id === "string" && typeof sa.client_email === "string" &&
        typeof sa.private_key === "string") return sa;
  } catch { /* secret mal collé */ }
  return null;
}

async function importKey(pem: string): Promise<CryptoKey> {
  const b64 = pem.replace(/-----[^-]+-----/g, "").replace(/\\n|\s/g, "");
  const der = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
  return await crypto.subtle.importKey(
    "pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"],
  );
}

/** Jeton signé RS256 échangé contre un jeton d'accès OAuth 2. */
export async function signedAssertion(sa: ServiceAccount, nowSeconds: number): Promise<string> {
  const enc = (o: unknown) => encodeBase64Url(new TextEncoder().encode(JSON.stringify(o)));
  const header = enc({ alg: "RS256", typ: "JWT" });
  const claims = enc({
    iss: sa.client_email,
    scope: SCOPE,
    aud: sa.token_uri ?? "https://oauth2.googleapis.com/token",
    iat: nowSeconds,
    exp: nowSeconds + 3600,
  });
  const key = await importKey(sa.private_key);
  const sig = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(`${header}.${claims}`));
  return `${header}.${claims}.${encodeBase64Url(new Uint8Array(sig))}`;
}

export class FcmSender implements PushSender {
  private accessToken: { value: string; expiresAt: number } | null = null;

  constructor(
    private readonly sa: ServiceAccount,
    private readonly fetchFn: FetchFn = fetch,
    private readonly now: () => number = () => Date.now(),
  ) {}

  private async token(): Promise<string> {
    if (this.accessToken && this.accessToken.expiresAt > this.now() + 60_000) return this.accessToken.value;
    const assertion = await signedAssertion(this.sa, Math.floor(this.now() / 1000));
    const res = await this.fetchFn(this.sa.token_uri ?? "https://oauth2.googleapis.com/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
    });
    if (!res.ok) throw new Error(`oauth ${res.status}`);
    const json = await res.json();
    this.accessToken = { value: json.access_token, expiresAt: this.now() + (json.expires_in ?? 3600) * 1000 };
    return this.accessToken.value;
  }

  async send(m: PushMessage): Promise<SendResult> {
    let res: Response;
    try {
      res = await this.fetchFn(`https://fcm.googleapis.com/v1/projects/${this.sa.project_id}/messages:send`, {
        method: "POST",
        headers: { Authorization: `Bearer ${await this.token()}`, "Content-Type": "application/json" },
        body: JSON.stringify({
          message: {
            token: m.token,
            notification: { title: m.title, body: m.body },
            data: m.data,
            android: { priority: "high", notification: { sound: "default" } },
            apns: { payload: { aps: { sound: "default" } } },
          },
        }),
      });
    } catch {
      return "failed";
    }
    if (res.ok) {
      await res.body?.cancel();
      return "ok";
    }
    const text = await res.text();
    // Jeton désinstallé ou invalide : https://firebase.google.com/docs/cloud-messaging/manage-tokens
    if (res.status === 404 || /UNREGISTERED/.test(text) || (res.status === 400 && /registration token/i.test(text))) {
      return "invalid_token";
    }
    return "failed";
  }
}
