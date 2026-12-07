# Al-Qadhiya (القضية)

Application de courses partagées pour les couples — Flutter (iOS et Android), Supabase en région UE.
La spécification complète est dans [`SPEC.md`](SPEC.md).

## État : phases 1 à 5

- Projet Flutter, bundle `tn.alqadhiya.app`, nom affiché « القضية ».
- Interface en tunisien (derja), alphabet arabe, de droite à gauche, police Readex Pro embarquée.
- Textes dans `lib/l10n/app_ar.arb` (aucun texte en dur).
- Riverpod (état), go_router (navigation) ; écrans Connexion, Mes listes, Foyer, Réglages.
- Connexion par e-mail (Supabase Auth) ; Apple et Google câblés, à activer dans Supabase.
- Schéma complet avec Row Level Security : `supabase/migrations/`.
- Phase 2 : création du foyer, invitation par code, lien ou QR code (valable 7 jours), listes et
  articles synchronisés en temps réel, fiche article complète (F03) avec photo, catégories (F17).
- Phase 3 : bouton « زيد حاجة » avec saisie rapide (« 5 كعبات طماطم » → 5 pièces, F16), scan de
  code-barres avec Open Food Facts (F04), propositions avec photo à partir d'un nom, d'un lien ou
  d'une photo (F05) grâce à l'Edge Function `lookup-product` (`supabase/functions/`).
- Phase 4 : ajout vocal (F15). « قول بصوتك » enregistre 30 s maximum ; l'Edge Function `parse-voice`
  transcrit (Google ou OpenAI, au choix dans les réglages, pour comparer sur le tunisien) puis Claude
  extrait les articles ; un écran permet de corriger avant l'ajout.
- Phase 5 : mode courses (F11) — écran allumé, compteur « باقي », articles par rayon avec quantité et
  unité en gros (F16). Scan de vérification (F06) : vert « هي هي! », orange « قريبة » (même marque,
  autre format ou variante), rouge « منتوج آخر », avec son et vibration. Articles sans code-barres :
  photo de référence et critères, coche à la main (F07). Fin des courses → récapitulatif.
- Logo : koffa « Sticker pop », nom en Rakkas, fond blanc (`design/logo/`, `assets/brand/`).

## Lancer sur ton téléphone

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://<ton-projet>.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<clé publique>
```

Sans ces deux valeurs, l'application démarre quand même : la connexion affiche
« التطبيق مازال موش مربوط بالسرفور ».

## Brancher Supabase

1. Crée un projet sur supabase.com en **région UE** (par exemple Frankfurt, `eu-central-1`).
2. Applique les migrations : `supabase link --project-ref <ref>` puis `supabase db push`
   (ou colle les fichiers de `supabase/migrations/`, dans l'ordre, dans l'éditeur SQL).
3. Authentication → URL Configuration → ajoute `tn.alqadhiya.app://login-callback` aux Redirect URLs.
4. Copie l'URL du projet et la clé publique (Settings → API) dans les `--dart-define` ci-dessus.
5. Apple et Google : active les fournisseurs dans Authentication → Providers (clés Apple Developer et Google Cloud).
6. Recherche de produits : `supabase secrets set ANTHROPIC_API_KEY=<clé>` puis
   `supabase functions deploy lookup-product`. La clé reste sur le serveur, jamais dans l'application.
   Sans elle, le scan et la recherche par nom marchent avec Open Food Facts seul ; la photo est indisponible.
7. Voix : `supabase secrets set GOOGLE_SPEECH_API_KEY=<clé> OPENAI_API_KEY=<clé>` (l'une ou les deux),
   puis `supabase functions deploy parse-voice`. Google passe par `eu-speech.googleapis.com` ;
   pour OpenAI avec résidence des données UE, ajoute `OPENAI_BASE_URL=https://eu.api.openai.com/v1`.

## Vérifications

```bash
flutter analyze
flutter test
supabase/tests/run_local.sh   # migrations + scénarios RLS sur un Postgres 16 local (9 refus attendus)
cd supabase/functions && deno test tests/   # Edge Functions lookup-product et parse-voice
```
