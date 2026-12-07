# Publication sur l'App Store et Google Play

Tout ce qu'il faut pour publier Al-Qadhiya. La politique de confidentialité est complète ; il reste à la mettre en ligne.

| Fichier | Contenu |
| --- | --- |
| `fiche_ar.md`, `fiche_fr.md` | Nom, sous-titre, descriptions, mots-clés, notes de version (arabe et français) |
| `donnees.md` | Réponses « Sécurité des données » (Google) et « Confidentialité » (Apple), classification, public cible |
| `privacy/index.html` | Politique de confidentialité, français et derja, page autonome à héberger |
| `screenshots/ios/` | 5 captures iPhone 6,9" (1290 × 2796) |
| `screenshots/android/` | 5 captures téléphone Android (1080 × 2160) |
| `feature_graphic.png` | Bannière Google Play (1024 × 500) |
| `play_icon_512.png` | Icône Google Play (512 × 512) |
| `tools/check_lengths.py` | Vérifie les longueurs des fiches |
| `tools/store_shots.sh` | Régénère les captures |

Réglages communs : catégorie **Shopping** (App Store : « Shopping » ; Google Play : « Shopping »), application **gratuite**, sans achat intégré ni publicité. Langues des fiches : arabe et français.

## 1. Avant tout

1. Héberger `privacy/index.html` sur une adresse publique en HTTPS (par exemple GitHub Pages ou Netlify, gratuits).
2. Pays de diffusion : **monde entier** (Play Console : « Pays/régions » → tous ; App Store Connect : « Prix et disponibilité » → tous les pays).
3. Pour l'instant, deux comptes réels : Fares et sa femme, dans le même foyer, pour les tests sur téléphone. **Au moment d'envoyer en vérification**, Apple et Google demandent un identifiant et un mot de passe à utiliser : créer alors un compte dédié (e-mail et mot de passe, déjà dans un foyer avec une liste remplie) plutôt que de donner un compte personnel, et le noter dans « Informations pour la vérification » (Apple) et « Accès aux applications » (Google).
4. Vérifier que Supabase (région UE) et Firebase sont branchés comme indiqué dans le README principal, et que les Edge Functions sont déployées avec leurs secrets.

## 2. Android (Google Play)

Clé de signature, à créer une seule fois et à **garder précieusement** (sans elle, impossible de publier une mise à jour) :

```sh
keytool -genkey -v -keystore ~/alqadhiya-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
cp android/key.properties.example android/key.properties   # puis remplir
```

`android/key.properties` et les fichiers `.jks` sont ignorés par git.

Construire le paquet à envoyer :

```sh
flutter build appbundle --release --dart-define-from-file=config/firebase.json
# → build/app/outputs/bundle/release/app-release.aab
```

Dans la Play Console : créer l'application (nom « القضية »), activer la signature par Google Play, importer l'`.aab` dans un test interne, remplir la fiche, la sécurité des données, la classification et le public cible (`donnees.md`). Le lien de suppression de compte demandé par Google est `…/privacy/#suppression`.

## 3. iOS (App Store)

À faire sur un Mac avec Xcode et un compte Apple Developer :

1. Dans Xcode (`ios/Runner.xcworkspace`), onglet *Signing & Capabilities* : choisir l'équipe. L'identifiant `tn.alqadhiya.app` est déjà réglé. Vérifier que *Push Notifications* est présent. La connexion Apple passe par Supabase (page web), sans capacité Xcode à ajouter ; il faut en revanche régler le fournisseur Apple dans Supabase (Authentication → Providers).
2. Dans le portail Apple Developer : créer la clé APNs et l'envoyer dans Firebase (README principal, section notifications).
3. Construire :

```sh
flutter build ipa --release --dart-define-from-file=config/firebase.json
# → build/ios/ipa/*.ipa, à envoyer avec l'app Transporter ou Xcode
```

4. Dans App Store Connect : créer l'app, remplir les fiches arabe et française, la confidentialité (`donnees.md`), l'URL de la politique, le compte de test, puis envoyer en vérification. Le chiffrement est déjà déclaré (`ITSAppUsesNonExemptEncryption = false`).

## 4. Sauvegardes

L'offre gratuite de Supabase ne garde aucune sauvegarde gérée. Pour ne pas perdre les données en cas d'erreur, faire de temps en temps une copie soi-même :

```sh
supabase db dump --linked -f sauvegarde-$(date +%F).sql
```

Si vous passez à l'offre Pro (sauvegardes de 7 jours), mettre à jour la section 5 de la politique de confidentialité.

## 5. Numéro de version

La version est dans `pubspec.yaml` : `version: 1.0.0+1` (nom visible + numéro de build). À chaque envoi sur un store, augmenter le numéro après le `+` (1.0.0+2, 1.0.0+3…), et le nom visible pour une nouvelle version publique (1.0.1+4…).

## 6. Liste de vérification avant envoi

- [ ] Politique de confidentialité en ligne
- [ ] Compte de test créé, avec foyer et liste
- [ ] Les deux téléphones reçoivent bien les notifications en version release
- [ ] Connexion e-mail, Apple et Google testée en version release
- [ ] Scan, voix, mode courses et hors-ligne vérifiés sur un vrai iPhone et un vrai Android
- [ ] Export et suppression du compte testés
- [ ] `python3 store/tools/check_lengths.py` sans erreur
- [ ] Numéro de build augmenté

## Régénérer les images

```sh
python3 design/logo/make_check.py                     # SVG du logo et de l'icône
node design/logo/export_png.js design/logo/icon_a.svg assets/brand/icon.png 1024   # puis aplatir en RGB
node design/logo/export_png.js design/logo/icon_a_foreground.svg assets/brand/icon_foreground.png 1024
node design/logo/export_png.js design/logo/logo_check_a.svg assets/brand/logo.png 512
node design/logo/export_png.js design/logo/logo_check_a_square.svg build/splash_raw.png 1024
python3 design/logo/make_splash.py build/splash_raw.png   # écran de démarrage + bannière
dart run flutter_launcher_icons && dart run flutter_native_splash:create
store/tools/store_shots.sh                            # captures des stores
```
