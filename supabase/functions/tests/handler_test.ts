import { assert, assertEquals } from "jsr:@std/assert@1";
import { describe, handle } from "../lookup-product/handler.ts";
import type { MessagesApi } from "../_shared/claude.ts";
import type { Product } from "../_shared/product.ts";
import type { ProductStore } from "../_shared/store.ts";

class FakeStore implements ProductStore {
  rows: (Product & { household_id: string | null })[] = [];
  next = 1;
  caller(token: string) {
    return Promise.resolve(token === "good" ? { userId: "u1", householdId: "h1" } : null);
  }
  findByBarcode(barcode: string, householdId: string | null) {
    const rows = this.rows.filter((r) =>
      r.barcode === barcode && (r.household_id == null || r.household_id === householdId)
    );
    const row = rows.find((r) => r.household_id != null) ?? rows[0];
    return Promise.resolve(row ? strip(row) : null);
  }
  saveCatalog(p: Product) {
    const row = { ...p, id: `p${this.next++}`, household_id: null };
    this.rows.push(row);
    return Promise.resolve(strip(row));
  }
  saveForHousehold(p: Product, householdId: string) {
    const row = { ...p, id: `p${this.next++}`, household_id: householdId };
    this.rows.push(row);
    return Promise.resolve(strip(row));
  }
}

function strip(r: Product & { household_id: string | null }): Product {
  const { household_id: _, ...p } = r;
  return p;
}

const SAFIA = {
  code: "6194002410107",
  product_name: "Eau minérale naturelle",
  brands: "Safia",
  quantity: "1.5 L",
  image_front_url: "https://images.openfoodfacts.org/safia.jpg",
};

function fakeFetch(routes: Record<string, () => Response>) {
  const calls: string[] = [];
  const fn = ((input: string | URL | Request) => {
    const url = String(input instanceof Request ? input.url : input);
    calls.push(url);
    for (const [prefix, make] of Object.entries(routes)) {
      if (url.startsWith(prefix)) return Promise.resolve(make());
    }
    return Promise.resolve(new Response("nope", { status: 404 }));
  }) as typeof fetch;
  return { fn, calls };
}

const offProduct = (p: unknown) => () => Response.json({ status: 1, product: p });
const offSearchResult = (ps: unknown[]) => () => Response.json({ products: ps });

/** Claude factice : renvoie un appel à submit_products, éventuellement après une pause. */
function fakeClaude(products: unknown[], { pauseFirst = false } = {}) {
  const requests: Record<string, unknown>[] = [];
  const api: MessagesApi = {
    create(params) {
      requests.push(params as unknown as Record<string, unknown>);
      if (pauseFirst && requests.length === 1) {
        return Promise.resolve({
          content: [{ type: "server_tool_use", id: "s1", name: "web_search", input: { query: "x" } }],
          stop_reason: "pause_turn",
          container: { id: "c1", expires_at: "" },
        } as never);
      }
      return Promise.resolve({
        content: [{ type: "tool_use", id: "t1", name: "submit_products", input: { products } }],
        stop_reason: "tool_use",
        container: null,
      } as never);
    },
  };
  return { api, requests };
}

function post(body: unknown, token = "good") {
  return new Request("http://local/lookup-product", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
}

Deno.test("refuse un appel sans utilisateur", async () => {
  const res = await handle(post({ mode: "barcode", barcode: "6194002410107" }, "bad"), {
    store: new FakeStore(), claude: null, fetch: fakeFetch({}).fn,
  });
  assertEquals(res.status, 401);
});

Deno.test("barcode : Open Food Facts puis cache", async () => {
  const store = new FakeStore();
  const net = fakeFetch({ "https://world.openfoodfacts.org/api/v2/product/6194002410107": offProduct(SAFIA) });
  const deps = { store, claude: null, fetch: net.fn };

  const res = await handle(post({ mode: "barcode", barcode: "6194002410107" }), deps);
  assertEquals(res.status, 200);
  const { products } = await res.json();
  assertEquals(products[0].brand, "Safia");
  assertEquals(products[0].size_value, 1.5);
  assertEquals(products[0].size_unit, "l");
  assertEquals(products[0].id, "p1");
  assertEquals(store.rows[0].household_id, null);

  const again = await (await handle(post({ mode: "barcode", barcode: "6194002410107" }), deps)).json();
  assertEquals(again.products[0].id, "p1");
  assertEquals(net.calls.length, 1); // deuxième fois : servi par le cache
});

Deno.test("barcode inconnu : 404 not_found", async () => {
  const res = await handle(post({ mode: "barcode", barcode: "1234567890128" }), {
    store: new FakeStore(), claude: null,
    fetch: fakeFetch({ "https://world.openfoodfacts.org/api": () => Response.json({ status: 0 }) }).fn,
  });
  assertEquals(res.status, 404);
  assertEquals((await res.json()).error, "not_found");
});

Deno.test("name : web + Open Food Facts, trois propositions avec photo d'abord", async () => {
  const claude = fakeClaude([
    { brand: "Kellogg's", name: "Corn Flakes", variant: null, size_value: 375, size_unit: "g", barcode: null, image_url: null, source_url: "https://shop.tn/cf" },
    { brand: "Nestlé", name: "Corn Flakes", variant: null, size_value: 500, size_unit: "g", barcode: null, image_url: "https://shop.tn/n.jpg", source_url: "https://shop.tn/n" },
  ], { pauseFirst: true });
  const net = fakeFetch({
    "https://world.openfoodfacts.org/cgi/search.pl": offSearchResult([
      { code: "5050083497115", product_name: "Corn Flakes", brands: "Kellogg's", quantity: "500 g", image_front_url: "https://images.openfoodfacts.org/k.jpg" },
    ]),
  });
  const res = await handle(post({ mode: "name", query: "cornflakes" }), {
    store: new FakeStore(), claude: claude.api, fetch: net.fn,
  });
  const { products } = await res.json();
  assertEquals(products.length, 3);
  assert(products[0].image_url && products[1].image_url);
  assertEquals(products[2].image_url, null);

  // La pause est reprise avec le même conteneur, sans message utilisateur ajouté.
  assertEquals(claude.requests.length, 2);
  assertEquals(claude.requests[1].container, "c1");
  const msgs = claude.requests[1].messages as { role: string }[];
  assertEquals(msgs.map((m) => m.role), ["user", "assistant"]);
  assertEquals(claude.requests[0].model, "claude-opus-5-5");
  assertEquals(claude.requests[0].fallbacks, "default");
});

Deno.test("name : « autres propositions » exclut celles déjà vues", async () => {
  const claude = fakeClaude([]);
  const net = fakeFetch({
    "https://world.openfoodfacts.org/cgi/search.pl": offSearchResult([
      { code: "5050083497115", product_name: "Corn Flakes", brands: "Kellogg's", quantity: "500 g", image_front_url: "https://images.openfoodfacts.org/k.jpg" },
      { code: "7613035000000", product_name: "Corn Flakes", brands: "Nestlé", quantity: "375 g", image_front_url: "https://images.openfoodfacts.org/n.jpg" },
    ]),
  });
  const res = await handle(post({ mode: "name", query: "cornflakes", exclude: ["Kellogg's Corn Flakes 500 g"] }), {
    store: new FakeStore(), claude: claude.api, fetch: net.fn,
  });
  const { products } = await res.json();
  assertEquals(products.map((p: Product) => p.brand), ["Nestlé"]);
  const text = JSON.stringify(claude.requests[0].messages);
  assert(text.includes("rejected"));
});

Deno.test("name sans clé Claude : Open Food Facts seul", async () => {
  const net = fakeFetch({
    "https://world.openfoodfacts.org/cgi/search.pl": offSearchResult([SAFIA]),
  });
  const res = await handle(post({ mode: "name", query: "safia" }), {
    store: new FakeStore(), claude: null, fetch: net.fn,
  });
  assertEquals((await res.json()).products[0].brand, "Safia");
});

Deno.test("url : page lue sans modèle quand elle est complète", async () => {
  const html = `<script type="application/ld+json">{"@type":"Product","name":"Biscuit Major 250 g",
    "brand":"Major","image":"https://shop.tn/major.jpg"}</script>`;
  const claude = fakeClaude([]);
  const net = fakeFetch({
    "https://shop.tn/p/1": () => new Response(html, { headers: { "content-type": "text/html" } }),
  });
  const res = await handle(post({ mode: "url", url: "https://shop.tn/p/1" }), {
    store: new FakeStore(), claude: claude.api, fetch: net.fn,
  });
  const { products } = await res.json();
  assertEquals(products[0].brand, "Major");
  assertEquals(products[0].size_value, 250);
  assertEquals(claude.requests.length, 0);
});

Deno.test("url : adresse interne refusée", async () => {
  const res = await handle(post({ mode: "url", url: "http://169.254.169.254/latest/meta-data" }), {
    store: new FakeStore(), claude: null, fetch: fakeFetch({}).fn,
  });
  assertEquals(res.status, 422);
  assertEquals((await res.json()).error, "url_not_allowed");
});

Deno.test("url : redirection vers une adresse interne refusée", async () => {
  const net = fakeFetch({
    "https://short.tn/x": () => new Response(null, { status: 302, headers: { location: "http://127.0.0.1/admin" } }),
  });
  const res = await handle(post({ mode: "url", url: "https://short.tn/x" }), {
    store: new FakeStore(), claude: null, fetch: net.fn,
  });
  assertEquals(res.status, 422);
  assertEquals(net.calls.length, 1);
});

Deno.test("photo : code-barres lisible → fiche Open Food Facts", async () => {
  const claude = fakeClaude([
    { brand: "Safia", name: "Eau minérale", variant: null, size_value: 1.5, size_unit: "l", barcode: "6194002410107", image_url: null, source_url: null },
  ]);
  const net = fakeFetch({ "https://world.openfoodfacts.org/api/v2/product/6194002410107": offProduct(SAFIA) });
  const res = await handle(post({ mode: "photo", image: "aGVsbG8=", media_type: "image/jpeg" }), {
    store: new FakeStore(), claude: claude.api, fetch: net.fn,
  });
  const { products } = await res.json();
  assertEquals(products[0].source, "off");
  assertEquals(products[0].image_url, SAFIA.image_front_url);
  const content = (claude.requests[0].messages as { content: { type: string }[] }[])[0].content;
  assertEquals(content[0].type, "image");
});

Deno.test("photo : image invalide refusée", async () => {
  const res = await handle(post({ mode: "photo", image: "<svg>", media_type: "image/svg+xml" }), {
    store: new FakeStore(), claude: fakeClaude([]).api, fetch: fakeFetch({}).fn,
  });
  assertEquals(res.status, 400);
});

Deno.test("save : proposition web privée au foyer", async () => {
  const store = new FakeStore();
  const res = await handle(post({
    mode: "save",
    product: { brand: "Major", name: "Biscuit", size_value: 250, size_unit: "g", image_url: "https://shop.tn/m.jpg", source: "web" },
  }), { store, claude: null, fetch: fakeFetch({}).fn });
  const { product } = await res.json();
  assertEquals(product.id, "p1");
  assertEquals(store.rows[0].household_id, "h1");
  assertEquals(store.rows[0].source, "web");
});

Deno.test("save : une fiche off est relue à la source", async () => {
  const store = new FakeStore();
  const net = fakeFetch({ "https://world.openfoodfacts.org/api/v2/product/6194002410107": offProduct(SAFIA) });
  const res = await handle(post({
    mode: "save",
    product: { name: "Faux nom", barcode: "6194002410107", source: "off" },
  }), { store, claude: null, fetch: net.fn });
  const { product } = await res.json();
  assertEquals(product.name, "Eau minérale naturelle");
  assertEquals(store.rows[0].household_id, null);
});

Deno.test("describe", () => {
  assertEquals(describe({
    brand: "Safia", name: "Eau", variant: null, size_value: 1.5, size_unit: "l",
    barcode: null, image_url: null, source: "off", source_url: null,
  }), "Safia Eau 1.5 l");
});
