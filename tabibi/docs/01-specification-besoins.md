# Tabibi (طبيبي) : spécification des besoins

> Version 0.1 (brouillon du 13 décembre 2026), à relire et valider avec des médecins tunisiens.
> Les points marqués **[À VALIDER]** sont des hypothèses : il faut les confirmer, pas les tenir pour acquis.

## 1. Contexte et objectif

En Tunisie, beaucoup de cabinets médicaux privés travaillent encore sur papier, ou avec des logiciels
anciens, chers ou mal adaptés au pays : couverture CNAM, ordonnances bilingues, coupures d'internet.
Les plateformes existantes servent surtout à la **prise de rendez-vous en ligne**. Le travail fait **dans** le
cabinet est beaucoup moins bien couvert : dossier, ordonnance, documents, caisse.

**Objectif :** donner à tout médecin libéral en Tunisie un logiciel de cabinet simple, rapide et utilisable
sans formation, qui lui fait gagner du temps à chaque consultation et qui fonctionne même sans internet.

**Promesse produit :** « Une ordonnance propre en moins de 30 secondes, un dossier patient toujours à jour,
la caisse du jour sans effort. »

## 2. Utilisateurs

| Profil | Description | Besoins clés |
| --- | --- | --- |
| **Médecin** (utilisateur principal) | Généraliste ou spécialiste en libéral, seul ou en cabinet de groupe. Travaille sur un PC au bureau, parfois sur une tablette ou un téléphone. | Rapidité, ordonnances, historique du patient, confidentialité |
| **Secrétaire / assistante** | Accueil, téléphone, rendez-vous, encaissement | Agenda, salle d'attente, fiches administratives, caisse. **Aucun accès au contenu médical.** |
| **Patient** (indirect) | Reçoit des ordonnances, des documents et des rappels | Documents lisibles (arabe ou français), rappels de rendez-vous par WhatsApp |
| **Comptable** (indirect) | Reçoit un export des recettes | Export simple (tableur) |

**Spécialités ciblées en premier [À VALIDER] :** médecine générale, puis pédiatrie, cardiologie, gynécologie
et dermatologie. Le cœur du logiciel est commun à toutes. Les spécificités (courbes de croissance, suivi de
grossesse, etc.) viendront plus tard sous forme de modules.

## 3. Périmètre

### Version 1 (produit minimum)
Compte et cabinet, patients, agenda, salle d'attente, consultation, ordonnance, documents courants, couverture
CNAM et APCI, recettes, rappels WhatsApp, mode hors ligne, sauvegarde et export, reprise des dossiers papier
(photos, résumé guidé, import Excel ; la lecture des photos par l'IA est en S).

### Plus tard
Portail patient, téléconsultation, assistant vocal de consultation (F18, testé dès le pilote), modules de spécialité,
cabinets avec plusieurs sites, télétransmission CNAM (si elle est ouverte aux éditeurs), application patient.

## 4. Exigences fonctionnelles

Priorités : **M** = indispensable (version 1), **S** = souhaitable (version 1 si possible), **C** = plus tard.

### F01 : Compte et cabinet (M)
- Création de compte par e-mail et mot de passe. Double authentification pour le médecin (S).
- Profil du médecin : nom en français et en arabe, spécialité, numéro d'inscription au CNOM, code ou
  numéro de conventionnement CNAM **[À VALIDER : quels champs figurent sur une ordonnance ?]**, adresse,
  téléphone, horaires.
- En-tête du cabinet personnalisable (logo, texte en français et en arabe) pour tous les documents imprimés.

### F02 : Rôles et accès (M)
- Rôles **médecin** et **secrétaire**. Un médecin peut inviter une secrétaire.
- La secrétaire voit l'identité du patient, l'agenda, la salle d'attente et la caisse. Elle ne voit **jamais**
  les consultations, diagnostics, ordonnances ou notes.
- Verrouillage automatique après X minutes d'inactivité, puis déverrouillage par code PIN.

### F03 : Patients (M)
- Fiche : nom et prénom (en lettres latines, et en arabe si souhaité), date de naissance (ou âge
  approximatif), sexe, téléphone, adresse, CIN (facultatif), profession, médecin traitant, personne à prévenir.
- Antécédents médicaux, chirurgicaux, familiaux ; **allergies** (très visibles) ; traitements au long cours.
- Recherche instantanée par nom, téléphone ou CIN, y compris avec une orthographe approchée
  (« Mohamed », « Mohammed », « Med »).
- Détection des doublons au moment de la création.

### F04 : Couverture sociale (M)
- Régime : CNAM (filière publique, filière privée, système de remboursement), assurance privée ou mutuelle, ou
  aucune couverture **[À VALIDER : terminologie exacte et cas réels]**.
- Numéro d'affilié, assuré principal ou ayant droit.
- **APCI** (affection prise en charge intégralement) : maladie, date de début, **date d'échéance**, avec alerte
  avant l'échéance.

### F05 : Agenda et rendez-vous (M)
- Vue jour et semaine. Créneaux configurables et types de consultation (consultation, contrôle, acte), chacun
  avec une durée.
- Statut d'un rendez-vous : prévu, confirmé, arrivé, vu, absent, annulé.
- Création rapide depuis la fiche patient ou depuis un appel (recherche par numéro de téléphone).

### F06 : Salle d'attente du jour (M)
- Liste des patients du jour dans l'ordre d'arrivée, rendez-vous et patients sans rendez-vous mélangés.
- La secrétaire indique qu'un patient est arrivé. Le médecin le fait passer en consultation d'un clic.
- Temps d'attente affiché.

### F07 : Consultation (M)
- Motif, constantes (tension artérielle, pouls, température, poids, taille, **IMC calculé**, glycémie,
  saturation), examen clinique, diagnostic (texte libre ; code CIM-10 en S), conduite à tenir.
- **Notes privées** du médecin.
- Pendant la consultation, résumé visible à côté : allergies, antécédents, traitements en cours, dernières
  constantes.
- Comparaison avec les consultations précédentes (évolution du poids et de la tension, en S).

### F08 : Ordonnance (M), la fonction phare
- Recherche dans la **liste des médicaments commercialisés en Tunisie** par nom commercial ou par DCI,
  avec forme et dosage **[À VALIDER : source officielle et droits d'utilisation, voir §7]**.
- Posologie en quelques clics (« 1 cp × 3/j pendant 7 j ») et durée ; texte libre toujours possible.
- **Posologie traduite en arabe** pour le patient (option à cocher).
- **Modèles d'ordonnance** personnels (par exemple « angine adulte », « gastro-entérite enfant »).
- **Renouveler** une ordonnance précédente en un clic.
- **Alerte d'allergie** si un médicament correspond à une allergie connue.
- Alerte d'interaction médicamenteuse (C : elle demande une base de données fiable).
- Impression en A5 ou A4 avec l'en-tête du cabinet, date, nom et âge du patient (poids pour un enfant), et une
  zone pour la signature et le cachet.
- Ordonnance d'examens biologiques et radiologiques avec listes à cocher (S).

### F09 : Autres documents (M pour les trois premiers)
- Certificat médical (aptitude, repos, etc.) à partir de modèles modifiables.
- Lettre d'orientation à un confrère, pré-remplie avec le résumé du dossier.
- Compte rendu de consultation.
- Pièces jointes à la fiche patient : photo ou PDF d'une analyse, d'une radio ou d'un courrier (S).

### F10 : Suivi CNAM et APCI (S)
- Liste des patients dont l'APCI arrive à échéance dans les 30 prochains jours.
- Aide au remplissage des documents CNAM : informations à recopier, et impression sur formulaire si c'est
  possible **[À VALIDER avec des médecins : quels formulaires, sous quelle forme ?]**.

### F11 : Rappels aux patients (M)
- Rappel de rendez-vous la veille par **WhatsApp**, avec un message en arabe ou en français (modèle modifiable).
- Version 1 : bouton « Envoyer le rappel » qui ouvre WhatsApp avec le message déjà écrit (gratuit, sans
  intégration). Plus tard : envoi automatique (API WhatsApp Business ou SMS).
- Consentement du patient enregistré (accepte de recevoir des messages).

### F12 : Recettes et caisse (M)
- Montant des honoraires à la fin de chaque consultation, avec un tarif par défaut selon le type d'acte.
- Mode de paiement (espèces, chèque, virement, carte), gratuit, ou reste à payer.
- Caisse du jour (totaux par mode de paiement), totaux du mois, export tableur (CSV ou Excel) pour le comptable.
- Note d'honoraires imprimable (S).

### F13 : Statistiques simples (S)
- Nombre de consultations par jour et par mois, recettes, nouveaux patients, diagnostics les plus fréquents.

### F14 : Hors ligne (M)
- **Tout le travail du jour** (patients, consultations, ordonnances, impression, caisse) fonctionne **sans
  internet**. La synchronisation se fait au retour de la connexion, sans perte de données.
- Indicateur clair : « Synchronisé », « En attente (3 modifications) » ou « Hors ligne ».

### F15 : Langues (M)
- Interface en **français** par défaut **[À VALIDER : la plupart des médecins tunisiens travaillent-ils en
  français ?]**, en arabe en option (de droite à gauche).
- Documents remis au patient en français, en arabe ou bilingues, au choix pour chaque document.

### F16 : Données, sauvegarde et export (M)
- Sauvegarde automatique sur le serveur et sauvegarde locale chiffrée.
- Export complet des données du cabinet (le médecin reste propriétaire de ses données).
- Fermeture du compte avec export préalable, en respectant les durées de conservation légales.
- **Journal d'accès** : qui a consulté ou modifié quel dossier, et quand.

### F17 : Reprise des dossiers papier (M, sauf mention contraire)
Objectif : passer du papier à Tabibi **sans arrêter le cabinet**, en commençant par les patients qui reviennent.
On ne cherche pas à tout numériser d'un coup.

**a. Au fil des consultations (méthode principale)**
- Statut de chaque patient : « Dossier papier à reprendre », « Pages photographiées, à valider » ou « Repris ».
  Ce statut est visible dans la salle d'attente, pour que la secrétaire pense à photographier le dossier pendant
  que le patient attend.
- **Photographier le dossier** avec la tablette ou le téléphone : détection des bords, redressement, plusieurs
  pages à la suite. Les photos sont jointes à la fiche, marquées « copie numérisée », avec la date et l'auteur.
  Elles ne passent **jamais** par la galerie du téléphone.
- La secrétaire peut photographier les pages, mais **ne peut pas les revoir** ensuite, car elles contiennent du
  contenu médical (F02).
- **Résumé guidé** pour le médecin, avec les photos affichées à côté : allergies, antécédents, traitement en cours,
  APCI, dernières constantes utiles. Objectif : moins de 2 minutes par patient.

**b. Lecture automatique par l'IA (S)**
- L'IA lit les photos (texte tapé et écriture manuscrite, en français ou en arabe) et **propose** de remplir les
  champs du résumé, en indiquant pour chacun si elle est sûre de sa lecture ou s'il faut vérifier.
- **Rien n'entre dans le dossier sans la validation du médecin**, champ par champ. Une **allergie** n'est jamais
  cochée d'avance : le médecin doit la confirmer en relisant la page.
- Chaque information reprise garde sa provenance : « Repris du dossier papier, validé par le Dr X le JJ/MM/AAAA ».
- La qualité de lecture doit être mesurée sur de vrais dossiers, anonymisés et avec l'accord des médecins,
  avant d'en faire un argument commercial **[À VALIDER]**.

**c. Import de listes existantes (M)**
- Import d'un fichier Excel ou CSV de patients : reconnaissance des colonnes (nom, prénom, téléphone, date de
  naissance, CIN), aperçu avant import, **détection des doublons**. Les patients importés sont marqués « dossier
  papier à reprendre ».
- Plus tard : import d'un agenda (Google Agenda, fichier) pour les rendez-vous à venir (C).

**d. Suivi et priorités (S)**
- Tableau de suivi : nombre de patients repris, nombre restant, et liste « à reprendre en priorité » (rendez-vous
  aujourd'hui ou demain, malades chroniques et APCI).

**e. Service de numérisation au démarrage (offre commerciale, C)**
- Pour les cabinets qui veulent aller vite : une personne formée vient au cabinet avec un scanner rapide, crée les
  fiches et joint les pages, sous engagement de confidentialité, sans jamais emporter de dossier.

**Règles**
- Les **originaux papier sont conservés** : la copie numérisée ne remplace pas l'obligation de conservation
  **[À VALIDER avec le juriste]**.
- Si la lecture par l'IA se fait sur un service situé hors de Tunisie, c'est un transfert de données de santé : même
  question que la décision D1 de l'architecture.

### F18 : Assistant vocal de consultation (S, version 2 après un pilote)
Objectif : le médecin **regarde son patient, pas son écran**. L'assistant écoute la consultation, résume au fur et à
mesure et signale les points d'attention. Le médecin garde la main sur tout ce qui entre dans le dossier.

**Écoute**
- Démarrage **uniquement après l'accord du patient**, enregistré (case cochée, heure, par qui). Affichette dans la
  salle d'attente et phrase type que le médecin peut lire au patient, en arabe et en français.
- Indicateur d'écoute toujours visible ; boutons **Pause** et **Arrêter** à tout moment (par exemple pour un
  examen intime ou un sujet que le patient ne veut pas voir écrit).
- Transcription du **dialecte tunisien mêlé de français**, de l'arabe et du français. Distinction médecin /
  patient (S).

**Résumé en cours de consultation**
- Résumé structuré mis à jour toutes les 15 à 30 secondes : motif, histoire de la maladie, automédication,
  examen et constantes **dits à voix haute** par le médecin, demandes du patient.

**Points d'attention** (rappels factuels, jamais un diagnostic ni une proposition de traitement)
- **Sécurité** : un médicament évoqué alors qu'une allergie est connue ; un antécédent ou un traitement en cours
  en rapport avec ce qui est dit (par exemple un asthme connu avec une gêne respiratoire).
- **Demandes du patient** non encore traitées : certificat, renouvellement, courrier.
- **Suivi** : APCI qui arrive à échéance, examen de suivi absent du dossier.
- **Informations manquantes** : constante non prise, durée d'un traitement non précisée.
- Chaque point peut être marqué « vu ». Le médecin peut signaler un point faux (pour améliorer l'outil).

**Fin de consultation**
- « Reporter dans la consultation » : remplit motif, examen et constantes. Le médecin **relit et corrige** avant
  d'enregistrer.
- Plus tard : brouillon d'ordonnance ou de certificat à partir de ce qui a été dit (C).

**Données**
- **L'audio n'est jamais conservé**. La transcription est supprimée à la fin de la consultation, sauf si le
  médecin choisit de la garder dans le dossier.
- Sans internet, l'assistant est indisponible ; la consultation se fait normalement.

**À valider**
- Consentement du patient et déclaration INPDP pour l'enregistrement de la voix **[À VALIDER avec le juriste]**.
- Un outil qui donne des recommandations cliniques peut être considéré comme un **dispositif médical**. On limite
  donc les points d'attention à des rappels factuels, et on demande un avis réglementaire **[À VALIDER]**.
- Qualité de la transcription du dialecte tunisien : à mesurer sur des consultations **jouées** (jeu de rôle),
  jamais sur de vrais patients avant validation.
- Mesures de réussite : part des résumés reportés sans correction, temps de saisie gagné par consultation, nombre
  de points d'attention jugés utiles par le médecin.

### F19 : Examens demandés et résultats (M, sauf mention contraire)
Objectif : **aucun examen demandé n'est oublié**, et le médecin lit plus vite les comptes rendus de radiologie,
d'IRM, de scanner, d'échographie et de biologie.

**Demande**
- Pendant la consultation, choix rapide des examens (biologie, imagerie, ECG…) avec l'**indication**, c'est-à-dire
  la question posée. Impression d'une demande d'examens A5 avec l'en-tête du cabinet.
- Chaque examen demandé est **suivi** : « En attente du résultat », « Résultat reçu, à lire », « Lu ».

**Réception du résultat**
- Le résultat est joint à l'examen qu'il complète : photo du compte rendu papier (par la secrétaire ou le médecin),
  PDF reçu par e-mail, ou plus tard envoyé directement par le laboratoire ou le centre de radiologie (C).
- Les **images** (radiographie, IRM, scanner, format DICOM) sont rattachées à l'examen, ou un lien vers le
  serveur du centre est enregistré. Visionneuse DICOM intégrée : C.
- La secrétaire peut joindre un résultat, mais ne peut pas le lire (F02).

**Lecture du compte rendu par l'IA (S)**
- Tabibi lit le **compte rendu écrit** par le radiologue ou le laboratoire. Il en tire la conclusion **citée
  telle quelle**, les valeurs hors des références du laboratoire, et indique si le compte rendu répond à la
  question posée.
- Points d'attention factuels, comme pour F18 : par exemple le rappel d'une allergie connue en rapport, ou des
  images non jointes au dossier.
- **Tabibi n'interprète pas les images lui-même.** Lire une IRM ou une radiographie à la place du radiologue
  relève d'un dispositif médical certifié. Une telle intégration n'est envisageable que plus tard, avec un
  logiciel certifié et un avis réglementaire **[À VALIDER]**.
- Le médecin marque le résultat comme **lu**, ajoute une note, et peut ajouter au dossier les antécédents proposés
  (après validation).

**Aide à la lecture des images (S) : une assistance au médecin, pas un travail de radiologue**
- **Visionneuse** : zoom, contraste, luminosité, inversion, comparaison avec une image antérieure ; format
  DICOM dans la vraie version.
- **Points d'attention tirés du contexte, jamais de l'image** : question posée, conclusion du compte rendu
  citée, absence de compte rendu (« l'image seule ne suffit pas »), image antérieure disponible pour comparer,
  antécédents utiles, allergies à signaler en cas d'injection de produit de contraste.
- **Grille de lecture systématique** à cocher, selon le type d'examen (par exemple thorax : qualité, médiastin,
  cœur, hiles, poumons, plèvre, coupoles, os). C'est un aide-mémoire ; ce que le médecin coche est enregistré
  avec l'examen.
- **Limite assumée** : Tabibi n'analyse pas les pixels et ne repère aucune zone sur l'image. Un repérage
  automatique (détection d'une fracture, d'une opacité…) est une fonction de **dispositif médical**, même
  présentée comme une aide. Il ne serait possible qu'en option, avec un **logiciel partenaire certifié**
  (marquage CE ou équivalent, autorisation en Tunisie), dont le nom et le statut seraient affichés à côté de chaque
  repérage, après avis réglementaire et contrat avec l'éditeur **[DÉCISION]**.

**Relances et information du patient**
- Liste des examens **sans résultat depuis plus de 3 semaines**, pour relancer le patient.
- Message WhatsApp « Vos résultats sont arrivés, merci de prendre rendez-vous ». Ce message **ne contient jamais
  de résultat**.
- Tableau « Examens » : résultats à lire, examens en attente, résultats lus récemment ; badge « Résultat à lire »
  dans la salle d'attente et dans le résumé du patient pendant la consultation.

### F20 : Certificats médicaux (M)
Objectif : un certificat juste et bien rédigé en moins d'une minute, et un **registre** qui protège le médecin.

**Types (modèles modifiables par le médecin)** **[À VALIDER : formulations et cas propres à la Tunisie]**
- Arrêt de travail (repos), avec le nombre de jours, la date de début et la date de fin calculée.
- Dispense ou repos scolaire.
- Aptitude au sport, en loisir ou en compétition.
- Non-contagion (école, crèche).
- Aptitude (emploi, concours, stage).
- Certificat prénuptial : contenu et examens exigés par la réglementation à vérifier.
- Constatation de lésions (coups et blessures) avec ITT : certificat médico-légal, faits rapportés « selon ses
  dires », aucun responsable désigné.
- Certificat libre. Plus tard : formulaires officiels (CNAM, décès, permis de conduire) selon la réglementation (C).

**Rédaction**
- Pré-rempli avec l'identité du patient et du médecin ; aperçu A5 en direct ; français, ou français et arabe pour
  les types courants.
- **Jamais antidaté** : la date de l'examen est toujours celle du jour, et une date de début dans le passé est
  refusée.
- **Secret médical** : aucun diagnostic sur les certificats remis à un tiers (employeur, école).
- Création en un clic depuis la consultation, ou depuis le point d'attention de l'assistant vocal quand le
  patient a demandé un certificat (F18).

**Registre**
- Numéro unique par cabinet (AAAA-NNNN), date, patient, type, statut.
- Un certificat enregistré **ne se modifie plus** : il peut être **annulé et remplacé** (le nouveau indique « annule
  et remplace le n° … »), ou réimprimé avec la mention **DUPLICATA**.
- La secrétaire voit le registre ; la rédaction et la réimpression sont réservées au médecin.
- Acte « Certificat seul » dans la caisse, pour les certificats délivrés sans consultation.

## 5. Exigences non fonctionnelles

| Domaine | Exigence |
| --- | --- |
| Rapidité | Ouvrir un dossier en moins d'1 s ; rédiger une ordonnance courante en moins de 30 s ; imprimer en moins de 3 s |
| Simplicité | Prise en main sans formation en moins de 15 minutes ; maximum 3 clics pour les actions fréquentes |
| Appareils | PC Windows (cas principal au cabinet), tablette Android, téléphone (consultation à domicile), Mac et iPhone en S |
| Réseau | Fonctionne hors ligne ; synchronisation économe pour une connexion 3G ou ADSL lente |
| Impression | Imprimantes courantes, formats A4 et A5, arabe correctement imprimé (lettres liées, droite à gauche) |
| Sécurité | Chiffrement des échanges et des données stockées (sur le serveur et sur l'appareil) ; mots de passe robustes ; verrouillage ; journal d'accès |
| Fiabilité | Aucune perte de données, même en cas de coupure de courant pendant la saisie (enregistrement continu) |
| Disponibilité | Le cabinet ne dépend pas du serveur pendant la journée, grâce au mode hors ligne |
| Accessibilité | Texte agrandissable, contrastes suffisants, gros boutons sur tablette |

## 6. Contraintes réglementaires (à valider avec un juriste)

- **Loi organique n° 2004-63** sur la protection des données à caractère personnel : les données de santé sont
  des données sensibles. Il faut une **déclaration ou une autorisation auprès de l'INPDP** (Instance nationale
  de protection des données personnelles). Il faut aussi définir qui est responsable du traitement : le médecin,
  l'éditeur, ou les deux.
- **Secret médical** (Code de déontologie médicale) : seul le médecin et les personnes autorisées accèdent au
  contenu médical.
- **Lieu d'hébergement** : héberger des données de santé hors de Tunisie peut demander une autorisation
  pour le transfert à l'étranger. **C'est une décision structurante pour l'architecture** (voir le document
  d'architecture, décision D1).
- **Durée de conservation** des dossiers médicaux : à déterminer.
- **Ordonnance** : mentions obligatoires à vérifier (identification du médecin, date, patient, signature,
  règles particulières pour les stupéfiants et les médicaments des tableaux).
- **CNAM** : règles de la convention médicale pour les documents et les APCI.

## 7. Dépendances externes

| Besoin | Source possible | Statut |
| --- | --- | --- |
| Liste des médicaments en Tunisie | Direction de la Pharmacie et du Médicament (DPM), Pharmacie Centrale de Tunisie, nomenclature CNAM | **À identifier** : format, mises à jour, droits |
| Codes des maladies | CIM-10 (OMS) | Libellés en français disponibles ; licence à vérifier |
| Envoi WhatsApp | Lien `wa.me` (version 1), puis API WhatsApp Business | Version 1 sans coût |
| SMS | Opérateur ou agrégateur tunisien | Plus tard |

## 8. Critères de réussite du produit minimum

- 5 médecins testeurs l'utilisent **chaque jour pendant 4 semaines**.
- Plus de 80 % des ordonnances de ces médecins sont faites dans Tabibi.
- Le temps moyen pour rédiger une ordonnance baisse de moitié par rapport à leur méthode actuelle.
- Aucune perte de données.
- Au moins 3 testeurs sur 5 se disent prêts à payer un abonnement.
- Au bout de 3 mois, plus de 80 % des patients vus pendant cette période ont un dossier repris dans Tabibi.

## 9. Questions ouvertes (à poser aux médecins testeurs)

1. Sur quel appareil travaillent-ils au cabinet ? PC Windows, Mac, tablette ? Ont-ils une imprimante ?
2. Ont-ils une secrétaire ? Que fait-elle exactement ?
3. Ordonnance : en français uniquement, ou parfois en arabe ? Format A5 ou A4 ? Papier pré-imprimé ?
4. Quels documents CNAM remplissent-ils chaque jour, et comment ?
5. Quelle est leur connexion internet au cabinet ? Les coupures sont-elles fréquentes ?
6. Quel prix mensuel leur paraît raisonnable ?
7. Qu'est-ce qui leur fait perdre le plus de temps aujourd'hui ?
8. Utilisent-ils déjà un logiciel ? Lequel ? Qu'est-ce qui leur déplaît ?
9. Combien de dossiers papier ont-ils ? Combien de patients reviennent dans l'année ? Comment les dossiers sont-ils classés ?
10. Ont-ils déjà des listes de patients dans Excel, dans un répertoire ou dans un autre logiciel ?
11. Accepteraient-ils de prêter quelques dossiers anonymisés pour tester la lecture automatique ?
12. Paieraient-ils pour un service de numérisation au démarrage ? Combien ?
13. Accepteraient-ils qu'un assistant écoute la consultation ? Pensent-ils que leurs patients accepteraient ?
14. Combien de temps passent-ils à écrire pendant et après chaque consultation ?
15. Comment reçoivent-ils aujourd'hui les résultats (papier apporté par le patient, e-mail, WhatsApp, plateforme du laboratoire) ? Combien par jour ?
16. Leur arrive-t-il de perdre la trace d'un examen demandé ?
