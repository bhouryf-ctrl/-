// Accès à la table products avec la clé de service (jamais exposée à l'application).

import { createClient, type SupabaseClient } from "jsr:@supabase/supabase-js@2";
import type { Product, ProductSource } from "./product.ts";

export interface ProductStore {
  /** Utilisateur connecté et son foyer ; null si le jeton est invalide. */
  caller(token: string): Promise<{ userId: string; householdId: string | null } | null>;
  /** Produit partagé (catalogue) ou du foyer qui porte ce code-barres. */
  findByBarcode(barcode: string, householdId: string | null): Promise<Product | null>;
  /** Enregistre une fiche Open Food Facts dans le catalogue partagé. */
  saveCatalog(product: Product, raw: Record<string, unknown> | null): Promise<Product>;
  /** Enregistre une proposition validée, visible du seul foyer. */
  saveForHousehold(product: Product, householdId: string): Promise<Product>;
}

const COLUMNS = "id, brand, name, variant, size_value, size_unit, barcode, image_url, source, source_url";

function fromRow(r: Record<string, unknown>): Product {
  return {
    id: r.id as string,
    brand: (r.brand as string) ?? null,
    name: r.name as string,
    variant: (r.variant as string) ?? null,
    size_value: r.size_value == null ? null : Number(r.size_value),
    size_unit: (r.size_unit as string) ?? null,
    barcode: (r.barcode as string) ?? null,
    image_url: (r.image_url as string) ?? null,
    source: r.source as ProductSource,
    source_url: (r.source_url as string) ?? null,
  };
}

function toRow(p: Product) {
  return {
    brand: p.brand,
    name: p.name,
    variant: p.variant,
    size_value: p.size_value,
    size_unit: p.size_unit,
    barcode: p.barcode,
    image_url: p.image_url,
    source: p.source,
    source_url: p.source_url,
  };
}

export class SupabaseProductStore implements ProductStore {
  constructor(private readonly db: SupabaseClient) {}

  static fromEnv(): SupabaseProductStore {
    const url = Deno.env.get("SUPABASE_URL");
    const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !key) throw new Error("server_not_configured");
    return new SupabaseProductStore(
      createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } }),
    );
  }

  async caller(token: string) {
    const { data, error } = await this.db.auth.getUser(token);
    if (error || !data.user) return null;
    const { data: profile } = await this.db
      .from("profiles").select("household_id").eq("id", data.user.id).maybeSingle();
    return { userId: data.user.id, householdId: (profile?.household_id as string) ?? null };
  }

  async findByBarcode(barcode: string, householdId: string | null) {
    let query = this.db.from("products").select(`${COLUMNS}, household_id`).eq("barcode", barcode);
    query = householdId
      ? query.or(`household_id.is.null,household_id.eq.${householdId}`)
      : query.is("household_id", null);
    const { data, error } = await query;
    if (error) throw error;
    if (!data?.length) return null;
    // Le produit du foyer passe avant le catalogue partagé.
    const own = data.find((r) => r.household_id != null);
    return fromRow(own ?? data[0]);
  }

  async saveCatalog(product: Product, raw: Record<string, unknown> | null) {
    if (product.barcode) {
      const existing = await this.findByBarcode(product.barcode, null);
      if (existing) return existing;
    }
    const { data, error } = await this.db
      .from("products")
      .insert({ ...toRow(product), raw, household_id: null })
      .select(COLUMNS)
      .single();
    if (error?.code === "23505" && product.barcode) {
      // Enregistré entre-temps par une autre requête.
      const existing = await this.findByBarcode(product.barcode, null);
      if (existing) return existing;
    }
    if (error) throw error;
    return fromRow(data);
  }

  async saveForHousehold(product: Product, householdId: string) {
    if (product.barcode) {
      const existing = await this.findByBarcode(product.barcode, householdId);
      if (existing) return existing;
    }
    const { data, error } = await this.db
      .from("products")
      .insert({ ...toRow(product), household_id: householdId })
      .select(COLUMNS)
      .single();
    if (error) throw error;
    return fromRow(data);
  }
}
