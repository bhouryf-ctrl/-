# Déclarations de données : Google Play et App Store

Réponses à reporter dans la Play Console (« Sécurité des données ») et dans App Store Connect (« Confidentialité de l'app »).
Elles décrivent le code tel qu'il est aujourd'hui. Si vous ajoutez un outil de statistiques, de suivi des plantages ou de publicité, il faut les revoir.

## Ce que l'application traite

| Donnée | Où elle va | Conservée ? | Pourquoi |
| --- | --- | --- | --- |
| E-mail, identifiant Apple ou Google | Supabase Auth (UE) | Oui, tant que le compte existe | Connexion |
| Prénom affiché, nom du foyer | Supabase (UE) | Oui | Afficher le foyer aux deux conjoints |
| Listes, articles, critères, notes, prix maximum | Supabase (UE) et base locale du téléphone | Oui | Fonction principale |
| Photos des articles et des remplacements | Supabase Storage (UE), dossier privé du foyer | Oui | Montrer le bon produit |
| Codes-barres scannés et verdicts | Supabase (UE) | Oui | Historique des courses, favoris |
| Enregistrement vocal (30 s max.) | Edge Function → Google Cloud Speech-to-Text (point d'accès UE) ou OpenAI (point d'accès UE), puis texte transcrit → Anthropic (Claude) | Non : traité puis oublié par l'application | Transformer la phrase en articles |
| Photo d'emballage, nom ou lien pour la recherche | Edge Function → Anthropic (Claude, recherche web) et Open Food Facts | La photo n'est gardée que si on l'ajoute à l'article | Trouver le produit et sa photo |
| Code-barres d'un produit inconnu | Open Food Facts | — (aucune donnée personnelle) | Fiche produit |
| Jeton de notification | Supabase (UE) → Firebase Cloud Messaging (Google) | Oui, jusqu'à la déconnexion | Notifications push |

Aucune publicité, aucun suivi entre applications, aucune vente de données, aucun outil de statistiques.
Toutes les communications sont chiffrées (HTTPS). Le compte et ses données se suppriment depuis l'application (Réglages → فسّخ الحساب).

## Google Play : « Sécurité des données »

- **L'application collecte-t-elle ou partage-t-elle des données ?** Oui.
- **Les données sont-elles chiffrées en transit ?** Oui.
- **Les utilisateurs peuvent-ils demander la suppression ?** Oui, dans l'application. Lien web de suppression : la section « Supprimer votre compte » de la politique de confidentialité (`…/privacy/#suppression`).
- **Partage** (au sens de Google : envoi à un tiers qui n'est pas un sous-traitant) : **aucun**. Supabase, Google Cloud, OpenAI, Anthropic et Firebase agissent comme sous-traitants (« fournisseurs de services »), ce qui n'est pas du partage selon Google.

| Catégorie Google | Type | Collectée | Facultative ? | Finalité | Traitée de façon éphémère ? |
| --- | --- | --- | --- | --- | --- |
| Informations personnelles | Nom | Oui | Oui (prénom libre) | Fonctionnement de l'appli, gestion du compte | Non |
| Informations personnelles | Adresse e-mail | Oui | Non | Gestion du compte | Non |
| Informations personnelles | ID utilisateur | Oui | Non | Gestion du compte | Non |
| Photos et vidéos | Photos | Oui | Oui | Fonctionnement de l'appli | Non |
| Fichiers audio | Enregistrements vocaux | Oui | Oui | Fonctionnement de l'appli | **Oui** |
| Activité dans l'appli | Autre contenu généré par l'utilisateur (listes, articles, notes) | Oui | Non | Fonctionnement de l'appli | Non |
| Activité dans l'appli | Historique des achats ? | **Non** : on ne gère aucun paiement | — | — | — |
| Appareil ou autres identifiants | Jeton de notification | Oui | Oui (notifications désactivables) | Fonctionnement de l'appli | Non |

Localisation, contacts, finances, santé, messages, navigation web, diagnostics : **non collectés**.

## App Store : « Confidentialité de l'app »

- **Suivi (tracking)** : Non. Pas de demande App Tracking Transparency.
- **Données liées à l'utilisateur** (toutes pour la finalité « Fonctionnalités de l'app », aucune pour la publicité ou les statistiques) :
  - Coordonnées : **Nom**, **Adresse e-mail** ;
  - Contenu utilisateur : **Photos ou vidéos**, **Données audio**, **Autre contenu utilisateur** ;
  - Identifiants : **Identifiant utilisateur**.
- **Données non collectées** : position, contacts, santé, finances, historique de navigation, historique de recherche, diagnostics, données d'utilisation, achats.

Note : Apple considère les données audio comme collectées même si elles ne sont pas conservées ; on les déclare donc.

## Autres questionnaires

- **Classification du contenu** (Google IARC et Apple) : aucun contenu sensible. Résultat attendu : tout public (3+ / 4+). La seule interaction entre utilisateurs a lieu dans le foyer, sur invitation : répondre « les utilisateurs peuvent communiquer » = non pour le public, puisque seul le conjoint invité voit le contenu.
- **Public cible** (Google) : 18 ans et plus (application pour couples) ; pas destinée aux enfants.
- **Application d'actualités, appli gouvernementale, prêts, santé** : non.
- **Accès aux fonctionnalités pour l'équipe de vérification** : fournir un compte de test avec un foyer déjà créé (voir `store/README.md`).
- **Chiffrement à l'exportation** (Apple) : seulement le HTTPS standard du système. `ITSAppUsesNonExemptEncryption` est déjà à `false` dans `Info.plist`.
