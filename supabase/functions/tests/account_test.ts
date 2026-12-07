import { assertEquals } from "jsr:@std/assert@1";
import { type AccountStore, handleAccount, photoPaths } from "../account/handler.ts";

class MemStore implements AccountStore {
  log: string[] = [];
  lastMember = false;
  async caller(token: string) {
    return token === "jwt-u1" ? "u1" : null;
  }
  async exportData(userId: string) {
    this.log.push(`export ${userId}`);
    return {
      account: { email: "a@b.tn" },
      lists: [{ items: [
        { label: "طماطم", photo_url: "h1/p.jpg", product: { image_url: "https://img/x.jpg" } },
        { label: "ماء", photo_url: null, substitutions: [{ photo_url: "https://img/y.jpg" }] },
      ] }],
    };
  }
  async signPhotos(paths: string[]) {
    return Object.fromEntries(paths.map((p) => [p, `https://signed/${p}`]));
  }
  async deleteData(userId: string) {
    this.log.push(`data ${userId}`);
    return this.lastMember ? "h1" : null;
  }
  async deletePhotos(h: string) {
    this.log.push(`photos ${h}`);
  }
  async deleteUser(userId: string) {
    this.log.push(`user ${userId}`);
  }
}

const call = (body: unknown, token = "jwt-u1") =>
  new Request("http://x/account", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

Deno.test("account : jeton obligatoire, action connue", async () => {
  const store = new MemStore();
  assertEquals((await handleAccount(call({ action: "export" }, "faux"), store)).status, 401);
  assertEquals((await handleAccount(call({ action: "tout" }), store)).status, 400);
  assertEquals(store.log, []);
});

Deno.test("account : export avec liens vers les photos privées", async () => {
  const res = await handleAccount(call({ action: "export" }), new MemStore());
  const data = await res.json();
  assertEquals(data.lists[0].items[0].photo_url, "https://signed/h1/p.jpg");
  assertEquals(data.lists[0].items[0].product.image_url, "https://img/x.jpg");
  assertEquals(data.lists[0].items[1].substitutions[0].photo_url, "https://img/y.jpg");
});

Deno.test("account : suppression, photos effacées seulement pour le dernier membre", async () => {
  const store = new MemStore();
  assertEquals(await (await handleAccount(call({ action: "delete" }), store)).json(),
    { deleted: true, household_deleted: false });
  assertEquals(store.log, ["data u1", "user u1"]);
  store.log = [];
  store.lastMember = true;
  await handleAccount(call({ action: "delete" }), store);
  assertEquals(store.log, ["data u1", "photos h1", "user u1"]);
});

Deno.test("photoPaths : seulement les chemins du bucket", () => {
  assertEquals(photoPaths({ a: [{ photo_url: "h/1.jpg" }, { photo_url: "http://x" }, { photo_url: "" }] }), ["h/1.jpg"]);
});
