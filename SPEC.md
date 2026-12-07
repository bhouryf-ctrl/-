# Al-Qadhiya — spécification pour Claude Code

> Source : onglet « Pour Claude Code » du cahier des charges Al-Qadhiya (القضية).

## Produit en bref

Al-Qadhiya (القضية, « les courses » en tunisien) est une application de courses partagées pour les couples. Le demandeur décrit chaque article à la voix, par scan, par lien ou par photo ; l'acheteur vérifie en rayon, par scan, qu'il prend le bon produit.

### Règles impératives

- Applications iOS et Android à partir d'un seul code Flutter.
- Interface en dialecte tunisien (derja), jamais en arabe littéraire, alphabet arabe, mise en page de droite à gauche, police arabe lisible (par exemple Noto Sans Arabic).
- Textes de l'interface regroupés dans un fichier de traduction, relu par le porteur de projet.
- Saisie vocale en tunisien, y compris mêlé de français.
- Liste, fiches et vérification par scan disponibles sans réseau.
- Données hébergées dans l'Union européenne ; export et suppression du compte depuis l'application.
- Ton bienveillant dans tous les messages : l'application aide le couple, elle ne surveille pas l'acheteur.
- Aucun texte en dur : tout passe par les fichiers de traduction.
- Aucune clé secrète dans l'application : les appels aux API externes passent par les Edge Functions Supabase.
- Si une information manque dans ce fichier, poser la question au lieu d'inventer.

## Stack technique

| Brique | Choix | Remarque |
| --- | --- | --- |
| Application | Flutter (Dart), Riverpod pour l'état, go_router pour la navigation | Un seul code iOS et Android, droite à gauche natif |
| Localisation | flutter_localizations et fichiers ARB, langue par défaut ar-TN | Textes en tunisien, alphabet arabe |
| Serveur | Supabase en région UE : Postgres, Auth, Realtime, Storage, Edge Functions | Synchronisation temps réel entre conjoints |
| Hors-ligne | Base locale Drift (SQLite) synchronisée avec Supabase | File d'attente des modifications faites sans réseau |
| Scan | mobile_scanner | Codes EAN-13, EAN-8 et UPC |
| Base produits | API Open Food Facts | Appelée depuis une Edge Function, résultat mis en cache dans `products` |
| Reconnaissance vocale | Service de transcription interchangeable, derrière une interface `SpeechToText` | Moteur à choisir après test sur le tunisien |
| Compréhension et recherche | API Claude (Anthropic) : extraction des articles, lecture des photos, recherche web | Appelée uniquement depuis les Edge Functions |
| Notifications | Firebase Cloud Messaging (Android, et iOS via APNs) | Liste envoyée, remplacement, fin de courses |
| Connexion | E-mail, Apple et Google via Supabase Auth | Invitation du conjoint par lien ou QR code |

## Modèle de données

Toutes les tables ont la Row Level Security activée : un membre ne voit que les données de son foyer.

```sql
households      (id, name, created_at)
profiles        (id = auth.users.id, display_name, household_id, push_token, created_at)
invitations     (id, household_id, code, expires_at, accepted_by)
shopping_lists  (id, household_id, title, status: draft|sent|shopping|done,
                 created_by, shopper_id, created_at, updated_at)
categories      (id, slug, name_ar, sort_order)
                 -- seed : fruits « غلة », legumes « خضرة », boucherie « جزار », à compléter
products        (id, barcode unique null, brand, name, variant, size_value, size_unit,
                 image_url, source: off|web|photo|manual, source_url, raw jsonb, updated_at)
list_items      (id, list_id, product_id null, label, category_id,
                 quantity numeric, unit: kg|g|piece|l|pack,
                 criteria, note, photo_url, max_price numeric,
                 substitution_rule: none|same_brand|shopper_choice,
                 status: pending|found|substituted|missing,
                 position, created_by, updated_at)
scans           (id, item_id, barcode, verdict: match|close|different, scanned_by, created_at)
substitutions   (id, item_id, proposed_product_id null, proposed_label, photo_url,
                 status: pending|accepted|refused|auto_applied, created_at, decided_at)
item_messages   (id, item_id, author_id, body, created_at)
```

## Écrans

| Écran | Contenu |
| --- | --- |
| Connexion | E-mail, Apple, Google |
| Foyer | Créer un foyer ou le rejoindre par lien ou QR code |
| Mes listes | Listes du foyer avec leur statut ; bouton nouvelle liste |
| Liste (demandeur) | Articles groupés par catégorie ; boutons micro, scan, lien, photo ; envoi de la liste |
| Fiche article | Produit, photo, quantité et unité, critères, règle de remplacement, prix maximum, note |
| Ajout vocal | Enregistrement, transcription, articles détectés à confirmer ou corriger |
| Image automatique du produit | Propositions de photos trouvées à partir d'un nom, d'un lien ou d'une photo ; le demandeur valide ou choisit la bonne |
| Mode courses (acheteur) | Articles par catégorie, gros boutons, unité bien visible, scan, compteur des restants |
| Résultat du scan | Verdict vert, orange ou rouge, avec icône, texte, son et vibration |
| Remplacement | Proposition par l'acheteur, décision du demandeur en un geste |
| Récapitulatif | Articles pris, remplacés, manquants |
| Réglages | Compte, foyer, notifications, export et suppression des données |

## Assistant vocal, recherche de produit et vérification

### Assistant vocal (Edge Function `parse-voice`)

1. L'application enregistre l'audio (30 secondes maximum) et l'envoie à `parse-voice`.
2. La fonction transcrit l'audio, puis demande à Claude d'extraire les articles au format JSON ci-dessous, avec la liste des catégories en contexte.
3. L'application affiche les articles détectés ; le demandeur confirme ou corrige avant l'ajout.

Phrase dictée : « نحبك تشري لي 5 كيلو طماطم و كيلو دجاج »

```json
{
  "transcript": "نحبك تشري لي 5 كيلو طماطم و كيلو دجاج",
  "items": [
    {"label": "طماطم", "quantity": 5, "unit": "kg", "unit_guessed": false, "category": "legumes"},
    {"label": "دجاج", "quantity": 1, "unit": "kg", "unit_guessed": false, "category": "boucherie"}
  ]
}
```

- « 5 كعبات طماطم » donne `quantity` 5 et `unit` piece.
- Unité non dite : l'assistant propose la plus probable et met `unit_guessed` à true ; l'application la signale comme à confirmer.

### Recherche de produit par nom, lien ou photo (Edge Function `lookup-product`)

1. Le demandeur tape ou dicte un nom (« cornflakes »), colle un lien ou prend une photo, par exemple une bouteille d'eau Safia ou un paquet de biscuits Major.
2. Nom seul : la fonction cherche sur le web et renvoie jusqu'à trois propositions avec photo. Lien : elle lit la page et en extrait le produit. Photo : Claude lit l'emballage (marque, nom, format, code-barres visible).
3. La fonction complète par une recherche web et Open Food Facts, et récupère une photo officielle.
4. Elle renvoie `brand`, `name`, `variant`, `size_value`, `size_unit`, `barcode`, `image_url`, `source_url`.
5. Le demandeur valide la bonne proposition ou en demande d'autres ; le produit est enregistré dans `products` et réutilisé ensuite.

### Verdict du scan en rayon

- `match` : le code-barres scanné est celui de l'article.
- `close` : même marque et même gamme, mais format ou variante différents.
- `different` : autre produit ; l'application propose de l'envoyer comme remplacement.
- Sans réseau, la comparaison se fait sur les produits déjà présents dans la base locale.

## Critères d'acceptation

Chaque fonction est terminée quand son critère est vérifié sur un iPhone et un téléphone Android réels.

| N° | Fonction | Critère d'acceptation |
| --- | --- | --- |
| F01 | Appairage du couple | Un utilisateur invite son conjoint par lien ou QR code ; après acceptation, les deux voient le même foyer |
| F02 | Temps réel | Un article ajouté sur un téléphone apparaît sur l'autre en moins de 2 secondes |
| F03 | Fiche article | La fiche enregistre nom, marque, variante, format, quantité, unité, photo, critères, note et prix maximum |
| F04 | Ajout par scan | Le scan d'un code-barres connu d'Open Food Facts remplit marque, nom, format et photo |
| F05 | Image automatique | Le nom « cornflakes », un lien ou une photo donne des propositions avec photo ; le demandeur valide la bonne |
| F06 | Vérification par scan | Le verdict s'affiche en moins d'une seconde, avec couleur, icône, texte, son et vibration |
| F07 | Sans code-barres | L'article affiche sa photo de référence et ses critères ; l'acheteur le coche à la main |
| F08 | Remplacement | La proposition notifie le demandeur ; sa réponse met à jour l'article chez l'acheteur |
| F09 | Règle de remplacement | Sans réponse dans le délai réglé, la règle choisie pour l'article s'applique |
| F10 | Notifications | Une notification part à chaque événement : liste envoyée, courses commencées, remplacement demandé, courses terminées |
| F11 | Mode courses | Articles groupés par catégorie, compteur des restants, écran maintenu allumé |
| F12 | Favoris | Un article déjà acheté se réajoute en un geste |
| F15 | Assistant vocal | « نحبك تشري لي 5 كيلو طماطم » crée, après confirmation, l'article tomates, 5 kg, catégorie légumes |
| F16 | Unités | « 5 كعبات طماطم » crée 5 pièces ; l'unité s'affiche en gros dans le mode courses |
| F17 | Catégories | Chaque nouvel article reçoit une catégorie, modifiable par le demandeur |

## Plan de développement

Huit phases, chacune testable sur téléphone avant de passer à la suivante.

1. **Socle** : projet Flutter, thème arabe de droite à gauche, localisation ar-TN, navigation, projet Supabase en région UE, connexion.
2. **Foyer et listes** : création du foyer, invitation par lien ou QR code, listes et articles synchronisés en temps réel, catégories (F01, F02, F03, F17).
3. **Ajout d'articles** : scan et Open Food Facts, image automatique par nom, lien ou photo avec `lookup-product`, unités (F04, F05, F16).
4. **Assistant vocal** : enregistrement, `parse-voice`, écran de confirmation (F15).
5. **Mode courses et vérification** : mode courses, scan de vérification et verdicts, articles sans code-barres (F06, F07, F11).
6. **Remplacements et notifications** : proposition, décision, règle par défaut, notifications push (F08, F09, F10).
7. **Hors-ligne et finitions** : base locale et synchronisation, favoris, réglages, export et suppression du compte (F12).
8. **Publication** : icône et écran de démarrage tirés du logo, fiches App Store et Google Play, politique de confidentialité.

## Hors périmètre du MVP

Ne pas développer ces fonctions maintenant, mais ne rien construire qui les empêche plus tard.

- Photo du ticket et total dépensé (F13), échange par article (F14).
- Foyer élargi et accès invité par lien web.
- Budget, comparaison de prix, suggestions tirées de l'historique.
- Siri, Google Assistant, montre connectée, export vers les drives.
- Back-office web de suivi et de support.
