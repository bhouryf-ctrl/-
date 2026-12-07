// Edge Function account : export des données et suppression du compte.
// Toujours au nom de l'utilisateur du jeton : on ne peut ni exporter ni
// supprimer le compte de quelqu'un d'autre.

export interface AccountStore {
  /** Utilisateur du jeton, ou null s'il est invalide. */
  caller(token: string): Promise<string | null>;
  exportData(userId: string): Promise<Record<string, unknown>>;
  /** Liens temporaires vers les photos privées (chemin → URL). */
  signPhotos(paths: string[]): Promise<Record<string, string>>;
  /** Détache l'utilisateur ; renvoie le foyer supprimé s'il en était le dernier membre. */
  deleteData(userId: string): Promise<string | null>;
  deletePhotos(householdId: string): Promise<void>;
  deleteUser(userId: string): Promise<void>;
}

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

/** Chemins de photos privées (pas les URL d'images produit) présents dans l'export. */
export function photoPaths(data: unknown): string[] {
  const out = new Set<string>();
  const walk = (v: unknown) => {
    if (Array.isArray(v)) v.forEach(walk);
    else if (v && typeof v === "object") {
      for (const [k, x] of Object.entries(v)) {
        if (k === "photo_url" && typeof x === "string" && x && !/^https?:\/\//.test(x)) out.add(x);
        else walk(x);
      }
    }
  };
  walk(data);
  return [...out];
}

function replacePhotos(data: unknown, urls: Record<string, string>): unknown {
  if (Array.isArray(data)) return data.map((x) => replacePhotos(x, urls));
  if (data && typeof data === "object") {
    return Object.fromEntries(Object.entries(data).map(([k, v]) =>
      [k, k === "photo_url" && typeof v === "string" && urls[v] ? urls[v] : replacePhotos(v, urls)]
    ));
  }
  return data;
}

export async function handleAccount(req: Request, store: AccountStore): Promise<Response> {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  const userId = token ? await store.caller(token) : null;
  if (!userId) return json(401, { error: "unauthorized" });

  let action: unknown;
  try {
    action = (await req.json())?.action;
  } catch {
    return json(400, { error: "bad_request" });
  }

  if (action === "export") {
    const data = await store.exportData(userId);
    const paths = photoPaths(data);
    const urls = paths.length ? await store.signPhotos(paths) : {};
    return json(200, replacePhotos(data, urls));
  }

  if (action === "delete") {
    const household = await store.deleteData(userId);
    if (household) await store.deletePhotos(household);
    await store.deleteUser(userId);
    return json(200, { deleted: true, household_deleted: household !== null });
  }

  return json(400, { error: "bad_request" });
}
