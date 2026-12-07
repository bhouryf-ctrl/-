import { assertEquals } from "jsr:@std/assert@1";
import { cleanBarcode, normalizeSizeUnit, parseSize, toProduct } from "../_shared/product.ts";
import { mapOffProduct } from "../_shared/off.ts";
import { extractFromHtml, isPublicHttpUrl, pageText } from "../_shared/page.ts";
import { readProducts } from "../_shared/claude.ts";

Deno.test("parseSize lit les formats courants", () => {
  assertEquals(parseSize("500 g"), { value: 500, unit: "g" });
  assertEquals(parseSize("1,5 L"), { value: 1.5, unit: "l" });
  assertEquals(parseSize("33cl"), { value: 330, unit: "ml" });
  assertEquals(parseSize("6 x 1.5 l"), { value: 1.5, unit: "l" });
  assertEquals(parseSize("1 kg e"), { value: 1, unit: "kg" });
  assertEquals(parseSize("Safia 1.5L"), { value: 1.5, unit: "l" });
  assertEquals(parseSize("حليب 1 لتر"), { value: 1, unit: "l" });
  assertEquals(parseSize("pack"), null);
  assertEquals(parseSize(null), null);
});

Deno.test("normalizeSizeUnit", () => {
  assertEquals(normalizeSizeUnit("Gr"), ["g", 1]);
  assertEquals(normalizeSizeUnit("cl"), ["ml", 10]);
  assertEquals(normalizeSizeUnit("كيلو"), ["kg", 1]);
  assertEquals(normalizeSizeUnit("boîte"), null);
});

Deno.test("cleanBarcode garde EAN-8, UPC, EAN-13", () => {
  assertEquals(cleanBarcode("6 194002 410107"), "6194002410107");
  assertEquals(cleanBarcode("12345678"), "12345678");
  assertEquals(cleanBarcode("123"), null);
  assertEquals(cleanBarcode(undefined), null);
});

Deno.test("toProduct convertit les cl et refuse un nom vide", () => {
  const p = toProduct({ name: " Boga  Cidre ", size_value: 33, size_unit: "cl", image_url: "javascript:x" }, "web");
  assertEquals(p?.name, "Boga Cidre");
  assertEquals(p?.size_value, 330);
  assertEquals(p?.size_unit, "ml");
  assertEquals(p?.image_url, null);
  assertEquals(toProduct({ name: "" }, "web"), null);
});

Deno.test("mapOffProduct", () => {
  const p = mapOffProduct({
    code: "6194002410107",
    product_name: "Eau minérale naturelle",
    brands: "Safia,Sotumag",
    quantity: "1,5 l",
    image_front_url: "https://images.openfoodfacts.org/x.jpg",
  });
  assertEquals(p, {
    brand: "Safia",
    name: "Eau minérale naturelle",
    variant: null,
    size_value: 1.5,
    size_unit: "l",
    barcode: "6194002410107",
    image_url: "https://images.openfoodfacts.org/x.jpg",
    source: "off",
    source_url: "https://world.openfoodfacts.org/product/6194002410107",
  });
  assertEquals(mapOffProduct({ code: "1" }), null);
});

Deno.test("isPublicHttpUrl refuse les adresses internes", () => {
  assertEquals(isPublicHttpUrl("https://www.monoprix.tn/produit/1"), true);
  assertEquals(isPublicHttpUrl("http://localhost:8080/"), false);
  assertEquals(isPublicHttpUrl("http://127.0.0.1/"), false);
  assertEquals(isPublicHttpUrl("http://169.254.169.254/latest"), false);
  assertEquals(isPublicHttpUrl("http://10.0.0.4/"), false);
  assertEquals(isPublicHttpUrl("http://192.168.1.1/"), false);
  assertEquals(isPublicHttpUrl("http://[::1]/"), false);
  assertEquals(isPublicHttpUrl("ftp://example.com/"), false);
  assertEquals(isPublicHttpUrl("https://user:pw@example.com/"), false);
  assertEquals(isPublicHttpUrl("https://example.com:2375/"), false);
});

Deno.test("extractFromHtml lit le JSON-LD Product", () => {
  const html = `<html><head><title>Shop</title>
    <meta property="og:image" content="/og.jpg">
    <script type="application/ld+json">{"@context":"https://schema.org","@graph":[
      {"@type":"BreadcrumbList"},
      {"@type":"Product","name":"Biscuits Major Chocolat 250g","brand":{"@type":"Brand","name":"Major"},
       "image":["https://cdn.shop.tn/major.jpg"],"gtin13":"6191234567890"}]}</script>
    </head><body>x</body></html>`;
  const p = extractFromHtml({ url: "https://shop.tn/p/1", html });
  assertEquals(p?.name, "Biscuits Major Chocolat 250g");
  assertEquals(p?.brand, "Major");
  assertEquals(p?.image_url, "https://cdn.shop.tn/major.jpg");
  assertEquals(p?.barcode, "6191234567890");
  assertEquals(p?.size_value, 250);
  assertEquals(p?.size_unit, "g");
});

Deno.test("extractFromHtml se rabat sur Open Graph", () => {
  const html = `<meta property="og:title" content="Lait Délice 1L &amp; plus">
    <meta property="og:image" content="/img/lait.jpg">`;
  const p = extractFromHtml({ url: "https://shop.tn/p/2", html });
  assertEquals(p?.name, "Lait Délice 1L & plus");
  assertEquals(p?.image_url, "https://shop.tn/img/lait.jpg");
  assertEquals(p?.brand, null);
});

Deno.test("pageText enlève scripts et balises", () => {
  assertEquals(pageText("<p>a</p><script>x()</script><b>b</b>"), "a b");
});

Deno.test("readProducts filtre et limite", () => {
  const out = readProducts({
    products: [
      { name: "A", brand: "X", barcode: "123" },
      { name: "A", brand: "X", barcode: "123" },
      { name: "" },
      { name: "B" },
      { name: "C" },
    ],
  }, "web", 2);
  assertEquals(out.map((p) => p.name), ["A", "B"]);
  assertEquals(out[0].barcode, null);
  assertEquals(readProducts("x", "web", 3), []);
});
