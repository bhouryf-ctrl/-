# Tabibi (طبيبي) : architecture technique

> Version 0.1 (brouillon du 13 décembre 2026). Elle découle de la [spécification des besoins](01-specification-besoins.md).
> Les décisions marquées **[DÉCISION]** sont à trancher avant le développement de la vraie version.

## 1. Principes

1. **Le travail se fait d'abord sur l'appareil (« local d'abord »)** : toute la journée de travail se fait sur la
   base locale de l'appareil, et le serveur sert à synchroniser et sauvegarder. Une coupure d'internet ne bloque
   jamais une consultation (F14).
2. **Sécurité par défaut** : chiffrement partout, cloisonnement par cabinet, cloisonnement médecin / secrétaire
   dans la base de données elle-même, et pas seulement dans l'interface.
3. **Un seul code pour tous les appareils** : PC Windows, tablette, téléphone et web.
4. **Simplicité** : peu de briques, des services gérés, des technologies déjà maîtrisées (celles d'Al-Qadhiya).

## 2. Vue d'ensemble

```mermaid
flowchart LR
    subgraph Cabinet["Au cabinet (appareils)"]
        PC["PC Windows<br/>App Flutter"]
        TAB["Tablette / téléphone<br/>App Flutter"]
        DB1[("SQLite chiffrée<br/>(Drift + SQLCipher)")]
        DB2[("SQLite chiffrée")]
        PRN["Imprimante<br/>(PDF A4/A5)"]
        PC --- DB1
        TAB --- DB2
        PC --> PRN
    end

    subgraph Serveur["Serveur (Supabase)"]
        AUTH["Auth<br/>(e-mail, 2FA)"]
        PG[("Postgres<br/>+ Row Level Security")]
        ST["Storage<br/>(pièces jointes, logos)"]
        EF["Edge Functions<br/>(synchro, rappels, export)"]
        CRON["pg_cron<br/>(rappels, échéances APCI)"]
    end

    PC <-->|"HTTPS / synchro"| PG
    TAB <-->|"HTTPS / synchro"| PG
    PC --> AUTH
    EF --> PG
    CRON --> EF
    EF -->|"plus tard"| WA["API WhatsApp Business / SMS"]
    PC -->|"version 1 : lien wa.me"| WAU["WhatsApp du cabinet"]
```

## 3. Choix techniques

| Brique | Choix | Pourquoi |
| --- | --- | --- |
| Application | **Flutter (Dart)** : Windows, Android, iOS, macOS, web | Un seul code. Le PC Windows est le poste principal d'un cabinet. Vous maîtrisez déjà Flutter |
| État et navigation | Riverpod, go_router | Comme Al-Qadhiya |
| Base locale | **Drift (SQLite)** + **SQLCipher** (chiffrement) | Hors ligne complet, requêtes rapides, données chiffrées sur le disque |
| Serveur | **Supabase** : Postgres, Auth, Storage, Edge Functions, pg_cron | Row Level Security pour le cloisonnement, logiciel libre, donc **peut être hébergé en Tunisie** (voir D1) |
| Documents | Paquets `pdf` + `printing` | Génération de PDF A4/A5, aperçu, impression directe, police arabe embarquée |
| Polices | Noto Sans / Noto Naskh Arabic (ou Readex Pro) | Arabe imprimé correctement |
| Langues | flutter_localizations + fichiers ARB (fr par défaut, ar) | Aucun texte en dur |
| Recherche floue | Index FTS5 de SQLite + normalisation (accents, « Med » → « Mohamed ») | Recherche instantanée, même hors ligne |
| Rappels | Version 1 : lien `wa.me/216XXXXXXXX?text=...` ; plus tard : API WhatsApp Business via une Edge Function | Coût nul pour commencer |
| Tests | Tests unitaires Dart, tests de widgets, tests SQL de la Row Level Security (pgTAP) | La sécurité des données doit être testée automatiquement |
| CI | GitHub Actions : analyse, tests, compilation Windows et Android | |

## 4. Décisions structurantes

### D1 : Lieu d'hébergement des données [DÉCISION]
| Option | Avantages | Inconvénients |
| --- | --- | --- |
| A. Supabase Cloud (région UE) | Rien à gérer ; rapide à lancer ; vous connaissez déjà | Transfert de données de santé hors de Tunisie : **autorisation INPDP probablement nécessaire** ; argument commercial plus faible |
| B. Supabase **auto-hébergé chez un hébergeur tunisien** | Données en Tunisie ; argument de confiance fort pour les médecins | Il faut administrer le serveur : mises à jour, sauvegardes, surveillance |
| C. Hybride : prototype et tests en A avec données fictives, production en B | Rapide pour démarrer et conforme ensuite | Une migration à prévoir (même logiciel, donc simple) |

**Recommandation : C.** Le code est le même dans les trois cas, car Supabase est un logiciel libre auto-hébergeable.

### D2 : Synchronisation hors ligne
- Chaque ligne a un **UUID généré sur l'appareil**, ainsi que `created_at`, `updated_at`, `updated_by`,
  `deleted_at` (suppression logique) et `version`.
- Les modifications faites hors ligne vont dans une **file d'attente locale** (outbox), envoyée par lots au retour
  du réseau. Le serveur renvoie ensuite les changements depuis le dernier point de synchronisation (`updated_at`
  > curseur).
- **Conflits** : ils sont rares, car un dossier est généralement modifié par une seule personne à la fois.
  - Fiches administratives : la modification la plus récente gagne, **champ par champ**.
  - Consultations et ordonnances : **on n'écrase jamais**. Une ordonnance signée ou imprimée est figée ; une
    correction crée une nouvelle version.
  - Paiements : on ajoute des lignes, on ne modifie pas les lignes existantes.
- Réutilisation possible du mécanisme de file d'attente déjà écrit pour Al-Qadhiya (phase 7).

### D3 : Base des médicaments
- Table de référence `medicaments` en lecture seule, **versionnée**, téléchargée sur l'appareil, avec une mise à
  jour par différence.
- Source à identifier (DPM, PCT, CNAM). En attendant : saisie libre et liste personnelle du médecin, qui se
  remplit au fil de ses ordonnances.

### D4 : Cloisonnement médecin / secrétaire
- Les données médicales (consultations, ordonnances, documents, notes) sont dans des **tables séparées** des
  données administratives.
- Les règles de Row Level Security donnent accès à ces tables **uniquement au rôle `medecin`**.
- Sur l'appareil d'une secrétaire, ces tables ne sont **jamais synchronisées**.

### D5 : Reprise des dossiers papier (F17)
```mermaid
flowchart LR
    A["Secrétaire<br/>photographie les pages"] --> B["Photos chiffrées<br/>sur l'appareil"]
    B -->|"synchro"| C["Storage privé<br/>(bucket pages_papier)"]
    C --> D["Edge Function<br/>lecture des pages"]
    D --> E["Propositions<br/>(champ, valeur, confiance)"]
    E --> F["Médecin valide<br/>champ par champ"]
    F --> G["Dossier patient<br/>(avec provenance)"]
```
- **Capture** : paquet de numérisation de documents (détection des bords, redressement), images JPEG compressées
  (environ 300 Ko par page), chiffrées sur l'appareil, jamais enregistrées dans la galerie.
- **Stockage** : bucket Supabase Storage privé, accessible au seul rôle `medecin` du cabinet (règle sur le chemin
  `cabinet_id/patient_id/...`). L'appareil de la secrétaire envoie les pages, puis les efface de son stockage local
  une fois l'envoi confirmé.
- **Lecture automatique** : une Edge Function envoie les pages à un modèle de vision et récupère une **liste
  structurée** de propositions. Le fournisseur est derrière une interface `LecteurDossier`, ce qui permet de
  le changer, ou de l'héberger en Tunisie si la décision D1 l'exige **[DÉCISION]**. Sans réseau, la reprise
  reste possible en mode manuel (résumé guidé).
- **Validation** : une proposition ne devient une donnée médicale que par une action du médecin, enregistrée dans
  le journal d'accès. Les allergies ne sont jamais validées par défaut.
- **Import Excel ou CSV** : le fichier est lu sur l'appareil (aucun envoi avant validation). Une aide reconnaît
  les colonnes, la recherche floue repère les doublons, et l'import se fait par lot dans la file de synchronisation.

### D6 : Assistant vocal de consultation (F18)
```mermaid
flowchart LR
    M["Micro<br/>(PC, tablette ou téléphone)"] -->|"audio en continu"| T["Service de transcription<br/>(interface Transcripteur)"]
    T -->|"texte"| APP["App Tabibi<br/>transcription locale"]
    APP -->|"toutes les 15-30 s :<br/>contexte minimal + texte"| EF["Edge Function<br/>assistant-consultation"]
    EF --> LLM["Claude (API Anthropic)"]
    LLM -->|"JSON : résumé, points,<br/>champs proposés"| APP
    APP --> DOC["Médecin relit<br/>et reporte"]
```
- **Transcription** : fournisseur derrière une interface `Transcripteur`, comme `SpeechToText` dans Al-Qadhiya, où
  plusieurs moteurs sont déjà comparés sur le tunisien. Le moteur sera choisi après un banc d'essai sur des
  consultations jouées en derja.
- **Résumé et points d'attention** : une Edge Function appelle Claude avec une consigne fixe (rappels factuels
  seulement, ne rien inventer, réponse en JSON) et un **contexte minimal** : âge, sexe, allergies, antécédents,
  traitements, APCI. **Ni nom, ni CIN, ni téléphone** ne sont envoyés. Aucune clé d'API dans l'application.
- **Données** : l'audio n'est traité qu'en mémoire, jamais stocké. La transcription reste sur l'appareil pendant
  la consultation, puis elle est effacée, sauf choix du médecin. On garde seulement la trace du consentement et
  des points d'attention avec leur statut (pour l'amélioration et l'audit).
- **Fournisseurs** : contrats de traitement des données, options sans conservation. Si les services sont hors de
  Tunisie, la question rejoint la décision D1 **[DÉCISION]**.
- **Matériel** : un micro de table USB au cabinet, ou le téléphone posé sur le bureau.

### D7 : Examens et résultats (F19)
- **Pièces jointes** : comptes rendus (photo ou PDF) dans le même bucket privé que les pages papier (D5),
  rattachés à l'examen. Les images DICOM sont volumineuses : en version 1, on enregistre seulement un **lien**
  vers le serveur d'images du centre, ou on joint quelques images clés. Une visionneuse et un stockage DICOM
  complet (Orthanc, par exemple) viendront plus tard **[DÉCISION]**.
- **Lecture** : Edge Function `lecture-resultat`. Le PDF est d'abord transformé en texte, sinon la photo est
  lue par un modèle de vision (Claude). La sortie est en JSON : examen, date, centre, conclusion citée,
  valeurs avec leurs références, réponse à l'indication, points d'attention. Même consigne que D6 : rappels
  factuels, rien d'inventé. Le contexte envoyé est minimal (âge, sexe, indication, allergies, antécédents).
- **Interdit** : envoyer les images médicales elles-mêmes à un modèle généraliste pour les interpréter ou y
  repérer des zones.
- **Aide à la lecture des images** : visionneuse (DICOM dans la vraie version, par exemple avec Cornerstone.js),
  points d'attention calculés **à partir du dossier et du compte rendu seulement** (règles simples, sans IA sur
  l'image), grille de lecture par type d'examen (table `grilles_lecture`, modifiable), cases cochées enregistrées
  avec l'examen.
- **Option partenaire certifié (CADe)** **[DÉCISION]** : l'image est envoyée à l'API d'un éditeur certifié, qui
  renvoie des zones et des libellés. Tabibi les affiche dans un calque séparé, avec le nom du logiciel, sa version
  et son statut réglementaire, et le médecin peut les masquer. Prérequis : contrat de traitement de données,
  autorisation en Tunisie, lieu de traitement des images (décision D1).
- **Plus tard** : réception automatique depuis les laboratoires et les centres d'imagerie (e-mail dédié par
  cabinet, ou API des partenaires), avec rapprochement automatique patient et examen, confirmé par la secrétaire.

### D8 : Certificats et numérotation hors ligne (F20)
- Un certificat enregistré est **figé** : pas de modification, seulement une annulation (avec date et auteur) et
  un nouveau certificat qui le remplace. Le texte final est enregistré tel qu'imprimé, et pas seulement les
  champs, pour pouvoir le reproduire à l'identique.
- **Numérotation sans réseau** : deux appareils hors ligne ne doivent jamais donner le même numéro. Chaque
  appareil réserve un **bloc de numéros** auprès du serveur (par exemple 50) quand il est en ligne, et puise
  dedans. Le registre reste trié par numéro ; les trous éventuels (bloc non utilisé) sont visibles et expliqués.

## 5. Modèle de données (première version)

Toutes les tables ont un `cabinet_id` et la Row Level Security est activée : un membre ne voit que son cabinet.

```sql
-- Cabinet et utilisateurs
cabinets          (id, nom_fr, nom_ar, adresse, telephone, logo_url, entete jsonb, created_at)
membres           (id = auth.users.id, cabinet_id, role: medecin|secretaire, nom, nom_ar,
                   specialite, num_cnom, code_cnam, pin_hash, actif, created_at)

-- Administratif (médecin + secrétaire)
patients          (id, cabinet_id, nom, prenom, nom_ar, prenom_ar, date_naissance, sexe,
                   telephone, telephone2, adresse, cin, profession, consent_messages bool,
                   notes_admin, updated_at, deleted_at)
couvertures       (id, patient_id, regime: cnam_publique|cnam_privee|cnam_remboursement|assurance|aucune,
                   num_affilie, qualite: assure|conjoint|enfant|ascendant, organisme, valide_jusqu_au)
apci              (id, patient_id, libelle, date_debut, date_echeance, notes)
types_acte        (id, cabinet_id, libelle, duree_min, tarif_defaut)
rendez_vous       (id, cabinet_id, patient_id, medecin_id, debut, fin, type_acte_id,
                   statut: prevu|confirme|arrive|en_cours|vu|absent|annule, arrivee_at, notes)
paiements         (id, cabinet_id, patient_id, consultation_id null, montant, mode: especes|cheque|virement|carte,
                   statut: paye|du|gratuit, encaisse_par, encaisse_at)
rappels           (id, rendez_vous_id, canal: whatsapp|sms, envoye_at, statut)

-- Médical (médecin uniquement)
antecedents       (id, patient_id, type: medical|chirurgical|familial|gyneco, libelle, date, notes)
allergies         (id, patient_id, substance, dci null, reaction, gravite)
traitements_fond  (id, patient_id, medicament_id null, libelle, posologie, depuis, actif)
consultations     (id, cabinet_id, patient_id, medecin_id, rendez_vous_id null, date, motif,
                   ta_sys, ta_dia, pouls, temperature, poids, taille, glycemie, spo2,
                   examen, diagnostic, cim10 null, conduite, notes_privees, verrouillee bool)
ordonnances       (id, consultation_id null, patient_id, medecin_id, date, type: medicaments|biologie|imagerie,
                   langue_patient: fr|ar|bilingue, version, remplace_id null, imprimee_at)
lignes_ordonnance (id, ordonnance_id, medicament_id null, libelle, posologie, posologie_ar, duree, qsp, ordre)
modeles_ordo      (id, medecin_id, nom, lignes jsonb)
documents         (id, patient_id, medecin_id, type: certificat|orientation|compte_rendu|piece_jointe,
                   titre, contenu, fichier_url null, created_at)

-- Reprise des dossiers papier (médecin uniquement, sauf l'envoi des pages)
pages_papier      (id, cabinet_id, patient_id, storage_path, page_num, prise_par, prise_at,
                   statut: a_lire|lue|validee)
propositions      (id, page_id, patient_id, type: allergie|antecedent|traitement|apci|constante,
                   valeur jsonb, confiance: sure|a_verifier, statut: proposee|validee|rejetee,
                   validee_par, validee_at)
-- + patients.statut_papier: aucun|a_reprendre|photographie|repris
-- + colonne source sur antecedents, allergies, traitements_fond : saisie|papier (avec propositions.id)

-- Certificats (registre visible par la secrétaire, contenu médecin uniquement)
certificats       (id, cabinet_id, numero unique, patient_id, medecin_id, type, langue, champs jsonb,
                   texte_final, delivre_le, annule_le null, annule_par null, remplace_id null)
blocs_numeros     (id, cabinet_id, appareil_id, annee, debut, fin, reserve_le)

-- Examens (demande visible par la secrétaire ; résultat et lecture médecin uniquement)
examens           (id, cabinet_id, patient_id, consultation_id, type: biologie|imagerie|autre, libelle,
                   indication, demande_le, statut: demande|recu|lu, recu_le, lu_le, lu_par, note)
resultats         (id, examen_id, storage_path null, lien_images null, texte_extrait null,
                   lecture jsonb null, joint_par, joint_le)

-- Assistant vocal (médecin uniquement)
assistant_sessions(id, consultation_id, consentement_at, consentement_par, debut, fin,
                   transcription_gardee bool, transcription text null)
points_attention  (id, consultation_id, niveau: important|a_faire|info, texte,
                   statut: affiche|vu|signale_faux, created_at)

-- Référentiel et traçabilité
medicaments       (id, nom_commercial, dci, forme, dosage, conditionnement, labo, tableau, version_ref)
journal_acces     (id, cabinet_id, membre_id, action: lecture|creation|modification|impression|export,
                   table_cible, ligne_id, at)
```

## 6. Sécurité

| Menace | Mesure |
| --- | --- |
| Vol ou perte de l'ordinateur ou de la tablette | Base locale chiffrée (SQLCipher), clé dans le coffre du système (Windows DPAPI, Android Keystore, iOS Keychain) ; verrouillage par code PIN |
| Accès d'un autre cabinet | Row Level Security sur `cabinet_id`, testée automatiquement |
| Secrétaire voyant des données médicales | Tables séparées + Row Level Security par rôle + aucune synchronisation sur ses appareils (D4) |
| Vol de mot de passe | Double authentification pour les médecins ; sessions révocables ; alerte à la connexion d'un nouvel appareil |
| Interception | HTTPS (TLS 1.2 ou plus) uniquement |
| Perte de données | Sauvegardes quotidiennes du serveur (conservées 30 jours), export local chiffré à la demande |
| Abus interne | Journal d'accès qu'on ne peut que compléter, jamais modifier ; consultable par le médecin titulaire |
| Clés d'API exposées | Aucune clé secrète dans l'application : tout passe par les Edge Functions |

## 7. Organisation du code

```
tabibi/
├── docs/                    # spécification, architecture, décisions
├── prototype/               # étape 1 : démonstration avec données fictives
└── app/                     # vraie application (étape 3)
    ├── lib/
    │   ├── core/            # thème, routeur, i18n, base locale, synchro, sécurité
    │   ├── features/
    │   │   ├── auth/  cabinet/  patients/  agenda/  salle_attente/
    │   │   ├── consultation/  ordonnance/  documents/  caisse/  stats/
    │   └── l10n/            # app_fr.arb, app_ar.arb
    ├── test/
    └── supabase/
        ├── migrations/      # schéma + Row Level Security
        ├── functions/       # sync, rappels, export
        └── tests/           # tests pgTAP de la Row Level Security
```

## 8. Prototype (étape 1)

**But :** montrer l'idée à 3 à 5 médecins et recueillir leurs réactions. Ce n'est pas encore un logiciel destiné à
de vrais patients.

| Point | Choix |
| --- | --- |
| Forme | Application web qui s'ouvre dans un navigateur, partageable par un lien |
| Données | **Fictives uniquement**, stockées dans le navigateur ; aucun serveur |
| Écrans | Salle d'attente du jour → fiche patient → consultation → ordonnance (aperçu et impression A5, bilingue) → encaissement → caisse du jour ; agenda simple ; reprise d'un dossier papier (pages, lecture **simulée**, validation) et import d'une liste Excel ; assistant vocal (consultation jouée, ou vrai micro en jeu de rôle avec résumé par Claude) ; examens demandés, résultats et lecture simulée des comptes rendus ; certificats médicaux et registre |
| Technique | Page web légère (HTML, CSS, JavaScript) pour aller vite et la publier sans compilation. La vraie application reprendra les écrans validés en Flutter |
| Sortie attendue | Les réponses des médecins aux questions de la spécification (§9) et la liste des changements à faire |

## 9. Feuille de route

| Phase | Contenu | Durée indicative |
| --- | --- | --- |
| 0 | Spécification et architecture (ces documents), entretiens avec 5 médecins | 2 semaines |
| 1 | Prototype cliquable, tests auprès des médecins | 2 à 3 semaines |
| 2 | Démarches INPDP, choix de l'hébergement (D1), source des médicaments (D3) | En parallèle |
| 3 | Version 1 : compte, patients, agenda, salle d'attente, consultation, ordonnance, caisse, hors ligne, reprise des dossiers papier (photos, résumé guidé, import Excel), suivi des examens et pièces jointes | 8 à 12 semaines |
| 3 bis | Test de la lecture automatique sur des dossiers anonymisés, puis activation si la qualité est suffisante | 3 à 4 semaines, en parallèle |
| 4 | Pilote auprès de 5 médecins pendant 4 semaines, puis corrections | 4 à 6 semaines |
| 5 | Lancement commercial (abonnement), rappels automatiques, statistiques, modules de spécialité | |
| 6 | Assistant vocal : banc d'essai sur des consultations jouées en derja, avis juridique et réglementaire, puis pilote avec 3 médecins volontaires | 6 à 8 semaines |
