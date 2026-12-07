# Al-Qadhiya (القضية)

Application de courses partagées pour les couples — Flutter (iOS et Android), Supabase en région UE.
La spécification complète est dans [`SPEC.md`](SPEC.md).

## État : phases 1 et 2

- Projet Flutter, bundle `tn.alqadhiya.app`, nom affiché « القضية ».
- Interface en tunisien (derja), alphabet arabe, de droite à gauche, police Noto Sans Arabic embarquée.
- Textes dans `lib/l10n/app_ar.arb` (aucun texte en dur).
- Riverpod (état), go_router (navigation) ; écrans Connexion, Mes listes, Foyer, Réglages.
- Connexion par e-mail (Supabase Auth) ; Apple et Google câblés, à activer dans Supabase.
- Schéma complet avec Row Level Security : `supabase/migrations/`.
- Phase 2 : création du foyer, invitation par code, lien ou QR code (valable 7 jours), listes et
  articles synchronisés en temps réel, fiche article complète (F03) avec photo, catégories (F17).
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
2. Applique la migration : `supabase link --project-ref <ref>` puis `supabase db push`
   (ou colle `supabase/migrations/20261207000000_initial_schema.sql` dans l'éditeur SQL).
3. Authentication → URL Configuration → ajoute `tn.alqadhiya.app://login-callback` aux Redirect URLs.
4. Copie l'URL du projet et la clé publique (Settings → API) dans les `--dart-define` ci-dessus.
5. Apple et Google : active les fournisseurs dans Authentication → Providers (clés Apple Developer et Google Cloud).

## Vérifications

```bash
flutter analyze
flutter test
supabase/tests/run_local.sh   # migrations + scénarios RLS sur un Postgres 16 local
```
