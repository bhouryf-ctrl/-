// Textes des notifications, copiés de lib/l10n/app_ar.arb (clés « push… »).
// Un test Flutter vérifie que push_ar.json et l'ARB restent identiques.

import texts from "./push_ar.json" with { type: "json" };

export type PushKey = keyof typeof texts;

export function pushText(key: PushKey, vars: Record<string, string> = {}): string {
  return (texts[key] as string).replace(/\{(\w+)\}/g, (m, name) => vars[name] ?? m);
}
