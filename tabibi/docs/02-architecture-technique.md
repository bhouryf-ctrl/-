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
| Écrans | Salle d'attente du jour → fiche patient → consultation → ordonnance (aperçu et impression A5, bilingue) → encaissement → caisse du jour ; agenda simple |
| Technique | Page web légère (HTML, CSS, JavaScript) pour aller vite et la publier sans compilation. La vraie application reprendra les écrans validés en Flutter |
| Sortie attendue | Les réponses des médecins aux questions de la spécification (§9) et la liste des changements à faire |

## 9. Feuille de route

| Phase | Contenu | Durée indicative |
| --- | --- | --- |
| 0 | Spécification et architecture (ces documents), entretiens avec 5 médecins | 2 semaines |
| 1 | Prototype cliquable, tests auprès des médecins | 2 à 3 semaines |
| 2 | Démarches INPDP, choix de l'hébergement (D1), source des médicaments (D3) | En parallèle |
| 3 | Version 1 : compte, patients, agenda, salle d'attente, consultation, ordonnance, caisse, hors ligne | 8 à 12 semaines |
| 4 | Pilote auprès de 5 médecins pendant 4 semaines, puis corrections | 4 à 6 semaines |
| 5 | Lancement commercial (abonnement), rappels automatiques, statistiques, modules de spécialité | |
