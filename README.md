# Al-Qadhiya (القضية)

Application de courses partagées pour les couples — Flutter (iOS et Android), Supabase en région UE.
La spécification complète est dans [`SPEC.md`](SPEC.md).

## État : phases 1 à 8

- Projet Flutter, bundle `tn.alqadhiya.app`, nom affiché « القضية ».
- Interface en tunisien (derja), alphabet arabe, de droite à gauche, police Readex Pro embarquée.
  Français et anglais disponibles (`lib/l10n/app_fr.arb`, `app_en.arb`) : langue du téléphone par défaut,
  tunisien sinon, et choix gardé dans Réglages → Langue. Les noms des rayons sont traduits par leur slug.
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
- Phase 6 : bouton « ابعث الليستة ». En rayon, un produit orange ou rouge s'envoie comme « بديل »
  (ou une proposition à la main, avec photo, depuis la fiche) (F08). Le demandeur répond en un geste
  « إيه، خوذها » / « لا، خلّيها ». Sans réponse dans le délai du foyer (2, 5, 10 ou 15 min, 5 par
  défaut), le serveur applique la règle de l'article toutes les minutes (F09). Notifications push
  Firebase (F10) : liste envoyée, courses commencées, remplacement demandé, courses terminées.
- Phase 7 : hors-ligne avec une base locale Drift (SQLite) : listes, fiches et mode courses marchent
  sans réseau ; les modifications attendent dans une file et partent au retour (la dernière
  modification gagne, un article trouvé n'est jamais « décoché » par un envoi en retard). Scan sans
  réseau sur les produits déjà connus. Favoris « اللي نشريو ديما » (F12). Réglages : prénom, foyer,
  membres, export JSON et suppression du compte (Edge Function `account`).
- Logo : koffa « Sticker pop » avec pastille verte cochée, nom « القضية » en noir (Rakkas), fond blanc
  (`design/logo/`, `assets/brand/`).
- Phase 8 : icône du téléphone (koffa et coche, sans le nom ; icône adaptative Android), écran de
  démarrage blanc avec le logo complet, signature Android par `android/key.properties`, fiches des
  stores, déclarations de données, captures et politique de confidentialité : tout est dans
  [`store/`](store/README.md).

## Lancer sur ton téléphone

```bash
flutter pub get
cp config/firebase.example.json config/firebase.json   # puis remplis les valeurs
flutter run --dart-define-from-file=config/firebase.json
```

`config/firebase.json` contient seulement des valeurs publiques (URL et clé publique Supabase,
identifiants Firebase) ; il n'est pas versionné. Sans les valeurs Firebase, tout marche sauf les
notifications. Sans les valeurs Supabase, l'application démarre quand même : la connexion affiche
« التطبيق مازال موش مربوط بالسرفور ».

## Brancher Supabase

1. Crée un projet sur supabase.com en **région UE** (par exemple Frankfurt, `eu-central-1`).
2. Applique les migrations : `supabase link --project-ref <ref>` puis `supabase db push`
   (ou colle les fichiers de `supabase/migrations/`, dans l'ordre, dans l'éditeur SQL).
3. Authentication → URL Configuration → ajoute `tn.alqadhiya.app://login-callback` aux Redirect URLs
   (sert à la confirmation du compte et au lien « نسيت كلمة السر؟ »).
4. Copie l'URL du projet et la clé publique (Settings → API) dans les `--dart-define` ci-dessus.
5. Apple et Google : active les fournisseurs dans Authentication → Providers (clés Apple Developer et Google Cloud).
6. Recherche de produits : `supabase secrets set ANTHROPIC_API_KEY=<clé>` puis
   `supabase functions deploy lookup-product`. La clé reste sur le serveur, jamais dans l'application.
   Sans elle, le scan et la recherche par nom marchent avec Open Food Facts seul ; la photo est indisponible.
7. Voix : `supabase secrets set GOOGLE_SPEECH_API_KEY=<clé> OPENAI_API_KEY=<clé>` (l'une ou les deux),
   puis `supabase functions deploy parse-voice`. Google passe par `eu-speech.googleapis.com` ;
   pour OpenAI avec résidence des données UE, ajoute `OPENAI_BASE_URL=https://eu.api.openai.com/v1`.

8. Remplacements : rien à faire si l'extension `pg_cron` est disponible (la migration planifie
   `apply_expired_substitutions()` chaque minute). Sinon : Database → Extensions → active `pg_cron`,
   puis relance la migration `20261207030000_substitutions_notifications.sql`.
9. Export et suppression du compte : `supabase functions deploy account` (aucun secret en plus).

## Brancher les notifications (Firebase)

1. Crée un projet sur console.firebase.google.com, puis ajoute une app Android
   (`tn.alqadhiya.app`) et une app iOS (même identifiant).
2. Recopie dans `config/firebase.json` les valeurs de `google-services.json` et de
   `GoogleService-Info.plist` (voir `config/firebase.example.json`). Pas besoin de mettre ces
   fichiers dans le projet.
3. iOS : dans Apple Developer, crée une clé APNs (.p8) et ajoute-la dans Firebase → Paramètres du
   projet → Cloud Messaging. Dans Xcode, vérifie que la capability « Push Notifications » est bien
   là (le fichier `Runner.entitlements` est déjà dans le projet). Les notifications iOS ne marchent
   que sur un vrai iPhone.
4. Firebase → Paramètres du projet → Comptes de service → « Générer une nouvelle clé privée ».
   Puis, sans jamais mettre ce fichier dans l'app :
   `supabase secrets set FCM_SERVICE_ACCOUNT="$(cat compte-de-service.json)" NOTIFY_WEBHOOK_SECRET=<un long mot de passe au hasard>`
   et `supabase functions deploy notify --no-verify-jwt`.
5. Supabase → Database → Webhooks → nouveau webhook sur la table `notification_events`,
   événement **Insert**, type HTTP Request en POST vers
   `https://<ton-projet>.supabase.co/functions/v1/notify`, avec l'en-tête
   `x-notify-secret: <le même mot de passe>`.

## Vérifications

```bash
dart run build_runner build   # après une modification de lib/core/local/local_db.dart
flutter analyze
flutter test
supabase/tests/run_local.sh   # migrations + scénarios RLS sur un Postgres 16 local (18 refus attendus)
cd supabase/functions && deno test tests/   # Edge Functions lookup-product, parse-voice, notify et account
```

## Version web

Même code Flutter, servie par le site Render sous `/app/`. Elle parle directement à Supabase,
sans base locale ni hors-ligne, et sans notifications. Pour la reconstruire :

```
flutter build web --release --no-web-resources-cdn --base-href /app/ --dart-define-from-file=<url et clé publique>
rm -rf site/app && cp -r build/web site/app
(cd site/app && rm -f flutter.js.map canvaskit/*.symbols canvaskit/*/*.symbols canvaskit/skwasm* canvaskit/wimp*)
```

Dans Supabase → Authentication → URL Configuration, ajoute aussi `https://alqadhiya.onrender.com/app/`
aux Redirect URLs (confirmation du compte et mot de passe oublié depuis le navigateur).
