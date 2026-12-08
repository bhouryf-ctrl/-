// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'القضية';

  @override
  String get signInTitle => 'Bienvenue dans Al-Qadhiya';

  @override
  String get signInSubtitle => 'Vos courses à deux, sans prise de tête';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get signInButton => 'Se connecter';

  @override
  String get signUpButton => 'Créer un compte';

  @override
  String get switchToSignUp => 'Pas encore de compte ? Créez-en un';

  @override
  String get switchToSignIn => 'Déjà un compte ? Connectez-vous';

  @override
  String get orDivider => 'ou';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get emailInvalid => 'Cette adresse e-mail n\'est pas valide';

  @override
  String passwordTooShort(int min) {
    return 'Le mot de passe doit contenir au moins $min caractères';
  }

  @override
  String get authInvalidCredentials =>
      'E-mail ou mot de passe incorrect, vérifiez et réessayez';

  @override
  String get authErrorGeneric => 'Un petit souci est survenu, réessayez';

  @override
  String get checkEmailToConfirm =>
      'On vous a envoyé un e-mail : confirmez votre compte puis revenez vous connecter';

  @override
  String get backendNotConfigured =>
      'L\'application n\'est pas encore reliée au serveur';

  @override
  String get householdTitle => 'Le foyer';

  @override
  String get listsTitle => 'Mes listes';

  @override
  String get listsEmpty => 'Vous n\'avez encore aucune liste';

  @override
  String get newList => 'Nouvelle liste';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get accountSection => 'Compte';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get householdIntro =>
      'Pour commencer, créez votre foyer ou rejoignez celui où l\'on vous a invité';

  @override
  String get createHouseholdTitle => 'Créer un foyer';

  @override
  String get householdNameLabel => 'Nom du foyer';

  @override
  String get householdNameHint => 'Ex. : chez Sami et Meriem';

  @override
  String get createHouseholdButton => 'Créer le foyer';

  @override
  String get joinHouseholdTitle => 'Vous avez une invitation ?';

  @override
  String get inviteCodeLabel => 'Code d\'invitation';

  @override
  String get inviteCodeInvalid => 'Le code contient 8 lettres ou chiffres';

  @override
  String get joinHouseholdButton => 'Rejoindre le foyer';

  @override
  String get scanQrButton => 'Scanner le QR code';

  @override
  String get scanQrTitle => 'Pointez la caméra vers le QR code';

  @override
  String pendingInviteBanner(String code) {
    return 'Vous avez reçu une invitation avec le code $code';
  }

  @override
  String get householdAlreadyMember => 'Vous faites déjà partie d\'un foyer';

  @override
  String get inviteNotFound => 'Ce code est introuvable, vérifiez-le';

  @override
  String get inviteUsed => 'Cette invitation a déjà été utilisée';

  @override
  String get inviteExpired =>
      'Cette invitation a expiré, demandez-en une nouvelle';

  @override
  String get inviteTitle => 'Invitez votre partenaire';

  @override
  String inviteExplanation(String date) {
    return 'Faites scanner le QR code à votre partenaire ou envoyez-lui le lien. L\'invitation est valable jusqu\'au $date.';
  }

  @override
  String get inviteShareButton => 'Envoyer l\'invitation';

  @override
  String inviteShareMessage(String code, String link) {
    return 'Viens faire les courses avec moi sur Al-Qadhiya 🧺\nCode : $code\n$link';
  }

  @override
  String get inviteAction => 'Inviter';

  @override
  String get newListTitle => 'Nouvelle liste';

  @override
  String get listTitleLabel => 'Donner un nom à la liste';

  @override
  String get listTitleHint => 'Ex. : courses du samedi';

  @override
  String get create => 'Créer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get fieldRequired => 'Ce champ est obligatoire';

  @override
  String get numberInvalid => 'Saisissez un nombre valide';

  @override
  String get listStatusDraft => 'En préparation';

  @override
  String get listStatusSent => 'Envoyée';

  @override
  String get listStatusShopping => 'Courses en cours';

  @override
  String get listStatusDone => 'Terminée';

  @override
  String get listEmptyItems => 'La liste est vide, ajoutez un premier article';

  @override
  String get addItem => 'Ajouter un article';

  @override
  String itemDeleted(String label) {
    return '$label supprimé';
  }

  @override
  String get itemSheetNew => 'Nouvel article';

  @override
  String get itemSheetEdit => 'Modifier l\'article';

  @override
  String get itemLabel => 'Qu\'est-ce qu\'on achète ?';

  @override
  String get itemLabelHint => 'Ex. : tomates';

  @override
  String get itemBrand => 'Marque';

  @override
  String get itemVariant => 'Variante';

  @override
  String get itemVariantHint => 'Ex. : sans sel, light';

  @override
  String get itemSize => 'Contenance';

  @override
  String get itemSizeHint => 'Ex. : 1,5';

  @override
  String get itemSizeUnit => 'Unité de contenance';

  @override
  String get itemSizeUnitHint => 'L, g, ml…';

  @override
  String get itemQuantity => 'Quantité';

  @override
  String get itemUnit => 'Unité';

  @override
  String get itemCategory => 'Rayon';

  @override
  String get itemCriteria => 'Comment la voulez-vous ?';

  @override
  String get itemCriteriaHint => 'Ex. : tomates bien rouges, pas trop mûres';

  @override
  String get itemNote => 'Note';

  @override
  String get itemMaxPrice => 'Prix maximum (en dinars)';

  @override
  String get itemSubstitution => 'Si introuvable';

  @override
  String get itemPhoto => 'Photo';

  @override
  String get itemPhotoAdd => 'Ajouter une photo';

  @override
  String get itemPhotoCamera => 'Prendre une photo';

  @override
  String get itemPhotoGallery => 'Depuis la galerie';

  @override
  String get itemPhotoRemove => 'Retirer la photo';

  @override
  String get itemSectionProduct => 'Produit';

  @override
  String get itemSectionDetails => 'Détails';

  @override
  String get unitKg => 'kg';

  @override
  String get unitG => 'g';

  @override
  String get unitPiece => 'pièce';

  @override
  String get unitL => 'L';

  @override
  String get unitPack => 'paquet';

  @override
  String get substitutionNone => 'Ne pas remplacer';

  @override
  String get substitutionSameBrand => 'Remplacer par la même marque';

  @override
  String get substitutionShopperChoice =>
      'Au choix de la personne qui fait les courses';

  @override
  String get uncategorized => 'Sans rayon';

  @override
  String get loadError => 'Impossible de charger les informations, réessayez';

  @override
  String get retry => 'Réessayer';

  @override
  String get listsEmptyHint =>
      'Créez votre première liste et envoyez-la à votre partenaire';

  @override
  String get listEmptyItemsHint =>
      'Ajoutez ce dont vous avez besoin, votre partenaire le voit en direct';

  @override
  String get addItemTitle => 'Que voulez-vous ajouter ?';

  @override
  String get quickAddLabel => 'Écrivez l\'article et la quantité';

  @override
  String get quickAddHint => 'Ex. : 5 tomates';

  @override
  String get quickAddButton => 'Ajouter';

  @override
  String quickAdded(String label) {
    return 'Ajouté : $label';
  }

  @override
  String get lookupByName => 'Rechercher le produit';

  @override
  String get addByScan => 'Scanner le code-barres';

  @override
  String get addByLink => 'Coller le lien d\'un produit';

  @override
  String get addByPhoto => 'Photographier le produit';

  @override
  String get addByForm => 'Remplir la fiche complète';

  @override
  String get linkDialogTitle => 'Lien du produit';

  @override
  String get linkHint => 'https://…';

  @override
  String get linkInvalid => 'Ce lien n\'est pas valide';

  @override
  String get search => 'Rechercher';

  @override
  String get proposalsTitle => 'Choisissez le produit';

  @override
  String get proposalsLoading => 'Recherche en cours…';

  @override
  String get proposalPick => 'C\'est celui-là';

  @override
  String get proposalsMore => 'Voir d\'autres résultats';

  @override
  String get proposalsNone => 'Aucun produit trouvé';

  @override
  String get proposalsManual => 'Je l\'écris moi-même';

  @override
  String get lookupNotFoundBarcode =>
      'Ce code est inconnu, complétez la fiche à la main';

  @override
  String get lookupBadLink => 'Impossible de lire ce lien';

  @override
  String get lookupUnavailable =>
      'La recherche n\'est pas disponible pour le moment, continuez à la main';

  @override
  String get lookupError => 'Un problème est survenu, réessayez';

  @override
  String get scanBarcodeTitle => 'Pointez la caméra vers le code-barres';

  @override
  String get unitToConfirm => 'Vérifiez l\'unité';

  @override
  String get productSourceOff => 'Depuis Open Food Facts';

  @override
  String get productSourceWeb => 'Depuis le web';

  @override
  String get productSourcePhoto => 'Depuis la photo';

  @override
  String get productSourceManual => 'Saisi à la main';

  @override
  String get addByVoice => 'Dicter';

  @override
  String get voiceTitle => 'Dicter';

  @override
  String get voiceIntro =>
      'Appuyez sur le micro et dites ce que vous voulez acheter';

  @override
  String get voiceExample =>
      'Ex. : achète-moi 5 kilos de tomates et un kilo de poulet';

  @override
  String get voiceStart => 'Commencer l\'enregistrement';

  @override
  String get voiceStop => 'Terminer';

  @override
  String get voiceListening => 'Je vous écoute…';

  @override
  String voiceSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get voiceProcessing => 'Analyse en cours…';

  @override
  String get voiceHeard => 'Ce qu\'on a compris';

  @override
  String get voiceAddAll => 'Tout ajouter';

  @override
  String get voiceRetry => 'Réenregistrer';

  @override
  String get voiceRemoveItem => 'Retirer';

  @override
  String get voiceNoItems => 'Nous n\'avons rien compris, réessayez';

  @override
  String get voiceNothingHeard =>
      'Nous n\'avons rien entendu, rapprochez le téléphone et réessayez';

  @override
  String get voiceUnavailable =>
      'La dictée n\'est pas disponible pour le moment';

  @override
  String get voiceError => 'Un problème est survenu, réessayez';

  @override
  String get voiceMicDenied =>
      'Autorisez l\'accès au micro pour que l\'on puisse vous entendre';

  @override
  String voiceAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles ajoutés',
      one: '1 article ajouté',
    );
    return '$_temp0';
  }

  @override
  String voiceEngineUsed(String engine) {
    return 'Compris avec $engine';
  }

  @override
  String get settingsVoiceEngine => 'Moteur vocal';

  @override
  String get settingsVoiceEngineHint =>
      'Essayez les deux et gardez celui qui vous comprend le mieux';

  @override
  String get engineGoogle => 'Google';

  @override
  String get engineOpenai => 'OpenAI';

  @override
  String get shoppingTitle => 'Mode courses';

  @override
  String get shoppingStart => 'Commencer les courses';

  @override
  String get shoppingOpen => 'Reprendre les courses';

  @override
  String get shoppingRecap => 'Voir le récapitulatif';

  @override
  String shoppingRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count',
      zero: 'Tout est fait',
    );
    return '$_temp0';
  }

  @override
  String get shoppingScan => 'Scanner';

  @override
  String get shoppingFinish => 'Terminer les courses';

  @override
  String get shoppingFinishConfirmTitle => 'C\'est terminé ?';

  @override
  String shoppingFinishConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles ne sont pas cochés.',
      one: 'Un article n\'est pas coché.',
    );
    return '$_temp0 Ils seront comptés comme introuvables.';
  }

  @override
  String get shoppingFinishConfirm => 'Oui, c\'est terminé';

  @override
  String get shoppingEmpty => 'La liste est vide, il n\'y a rien à acheter';

  @override
  String get itemFound => 'Trouvé';

  @override
  String get itemMissing => 'Introuvable';

  @override
  String get itemBackToPending => 'Remettre dans la liste';

  @override
  String get itemCheckByScan => 'Scanner pour vérifier';

  @override
  String get itemStatusMissing => 'Introuvable';

  @override
  String get itemStatusFound => 'Dans le panier';

  @override
  String get verdictLookingUp => 'Vérification du produit…';

  @override
  String get verdictMatchTitle => 'C\'est le bon !';

  @override
  String get verdictMatchBody => 'C\'est bien le produit de la liste';

  @override
  String get verdictMatchAction => 'Mettre dans le panier';

  @override
  String get verdictCloseTitle => 'Presque, mais pas exactement';

  @override
  String get verdictCloseBody =>
      'Même marque, mais la contenance ou la variante diffère';

  @override
  String get verdictDifferentTitle => 'Autre produit';

  @override
  String get verdictDifferentBody => 'Ce n\'est pas celui de la liste';

  @override
  String get verdictNotInList => 'Ce produit n\'est pas dans la liste';

  @override
  String verdictExpected(String label) {
    return 'Dans la liste : $label';
  }

  @override
  String verdictScanned(String product) {
    return 'Dans votre main : $product';
  }

  @override
  String get verdictUnknownProduct => 'Produit inconnu';

  @override
  String get verdictRescan => 'Scanner à nouveau';

  @override
  String get verdictBack => 'Retour';

  @override
  String get recapTitle => 'Récapitulatif des courses';

  @override
  String get recapThanks => 'Merci, bravo !';

  @override
  String get recapFound => 'Achetés';

  @override
  String get recapSubstituted => 'Remplacés';

  @override
  String get recapMissing => 'Introuvables';

  @override
  String get recapPending => 'En attente de réponse';

  @override
  String get recapBackToLists => 'Retour aux listes';

  @override
  String get sendList => 'Envoyer la liste';

  @override
  String get listSentSnack => 'Liste envoyée';

  @override
  String get verdictPropose => 'Proposer en remplacement';

  @override
  String get substitutionSent => 'Remplacement proposé, en attente de réponse';

  @override
  String get substitutionWaiting => 'En attente de réponse';

  @override
  String get detailPropose => 'Proposer un remplacement';

  @override
  String get proposeTitle => 'Proposer un remplacement';

  @override
  String proposeHint(String item) {
    return 'Qu\'avez-vous trouvé à la place de $item ?';
  }

  @override
  String get proposeLabel => 'Remplacement';

  @override
  String get proposeAddPhoto => 'Le photographier';

  @override
  String get proposeChangePhoto => 'Changer la photo';

  @override
  String get proposeSend => 'Envoyer';

  @override
  String get substitutionTitle => 'Remplacement';

  @override
  String get substitutionAsked => 'Dans la liste';

  @override
  String get substitutionProposed => 'Remplacement proposé';

  @override
  String get substitutionAccept => 'Oui, prends-le';

  @override
  String get substitutionRefuse => 'Non, laisse';

  @override
  String substitutionTimeLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Encore $minutes minutes pour répondre',
      one: 'Encore 1 minute pour répondre',
      zero: 'Moins d\'une minute pour répondre',
    );
    return '$_temp0';
  }

  @override
  String substitutionRuleHint(String rule) {
    return 'Sans réponse : $rule';
  }

  @override
  String get substitutionAccepted => 'Remplacement accepté';

  @override
  String get substitutionRefused => 'Remplacement refusé';

  @override
  String get substitutionAutoApplied =>
      'Délai écoulé, la règle choisie a été appliquée';

  @override
  String get substitutionAlreadyDecided =>
      'Ce remplacement a déjà reçu une réponse';

  @override
  String get substitutionPendingPill => 'Un remplacement vous attend';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsHint =>
      'Liste envoyée, courses commencées, remplacement, courses terminées';

  @override
  String get settingsNotificationsUnavailable =>
      'Les notifications ne sont pas encore disponibles dans cette version';

  @override
  String get notificationsDenied =>
      'Les notifications sont bloquées sur le téléphone, vous pouvez les activer dans ses réglages';

  @override
  String get settingsSubstitutionDelay => 'Délai de réponse aux remplacements';

  @override
  String get settingsSubstitutionDelayHint =>
      'Sans réponse à temps, la règle choisie pour l\'article s\'applique';

  @override
  String delayOption(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get pushOpen => 'Voir';

  @override
  String get pushListSentTitle => 'Nouvelle liste';

  @override
  String pushListSentBody(String title, String name) {
    return '$title — de $name';
  }

  @override
  String get pushShoppingStartedTitle => 'Les courses ont commencé';

  @override
  String pushShoppingStartedBody(String title, String name) {
    return '$name est au magasin : $title';
  }

  @override
  String get pushSubstitutionTitle => 'Un remplacement ?';

  @override
  String pushSubstitutionBody(String item, String proposal) {
    return 'Plus de $item. On prend $proposal ?';
  }

  @override
  String get pushShoppingDoneTitle => 'Courses terminées';

  @override
  String pushShoppingDoneBody(String title) {
    return '$title — merci ! Voir le récapitulatif';
  }

  @override
  String get pushSomeone => 'Quelqu\'un du foyer';

  @override
  String get genericError => 'Un problème est survenu, réessayez';

  @override
  String get offlineBanner =>
      'Pas d\'Internet, on enverra dès le retour de la connexion';

  @override
  String offlinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications pas encore envoyées',
      one: '1 modification pas encore envoyée',
    );
    return '$_temp0';
  }

  @override
  String get offlineUnavailable =>
      'Cette action nécessite Internet, réessayez une fois connecté';

  @override
  String get addFromFavorites => 'Nos achats habituels';

  @override
  String get favoritesTitle => 'Nos achats habituels';

  @override
  String get favoritesEmpty => 'Aucun achat pour l\'instant';

  @override
  String get favoritesEmptyHint =>
      'Après vos courses, les articles achetés apparaîtront ici';

  @override
  String favoriteAdded(String label) {
    return '$label ajouté';
  }

  @override
  String get favoriteInList => 'Déjà dans la liste';

  @override
  String favoriteRemoved(String label) {
    return '$label retiré d\'ici';
  }

  @override
  String favoriteTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acheté $count fois',
      one: 'Acheté 1 fois',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get displayNameLabel => 'Votre prénom';

  @override
  String get displayNameHint => 'Pour que le foyer sache qui a envoyé quoi';

  @override
  String get displayNameEmpty => 'Prénom non renseigné';

  @override
  String get householdSection => 'Foyer';

  @override
  String get householdMembers => 'Membres du foyer';

  @override
  String memberYou(String name) {
    return '$name (vous)';
  }

  @override
  String get memberUnnamed => 'Sans nom';

  @override
  String get dataSection => 'Vos données';

  @override
  String get exportData => 'Exporter vos données';

  @override
  String get exportDataHint => 'Un fichier avec toutes vos listes et articles';

  @override
  String get exportSubject => 'Mes données Al-Qadhiya';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountHint =>
      'Votre compte et votre prénom seront supprimés';

  @override
  String get deleteConfirmTitle => 'Vous êtes sûr ?';

  @override
  String get deleteConfirmBodyShared =>
      'Votre compte sera supprimé. Le foyer et les listes restent pour les autres membres.';

  @override
  String get deleteConfirmBodyAlone =>
      'Vous êtes seul dans le foyer : le compte, le foyer, les listes et les photos seront tous supprimés.';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get deleteFinalTitle => 'Dernière question';

  @override
  String get deleteFinalBody =>
      'C\'est irréversible. Supprimer le compte maintenant ?';

  @override
  String get deleteFinalConfirm => 'Oui, supprimer';

  @override
  String get appSection => 'Application';

  @override
  String get verdictTakeAnyway => 'Je le prends quand même';

  @override
  String get shoppingAllDone => 'Tout est trouvé, bravo !';

  @override
  String get shoppingFinishShort => 'Terminer';

  @override
  String get itemInBasket => 'Dans le panier';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordNeedEmail =>
      'Écrivez votre e-mail ci-dessus et on vous enverra un lien';

  @override
  String get forgotPasswordSent =>
      'On vous a envoyé un e-mail avec un lien pour choisir un nouveau mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get newPasswordTitle => 'Nouveau mot de passe';

  @override
  String get newPasswordBody =>
      'Choisissez un nouveau mot de passe pour votre compte.';

  @override
  String get newPasswordSave => 'Enregistrer le mot de passe';

  @override
  String get newPasswordSaved => 'Mot de passe modifié';

  @override
  String get startShoppingConfirmTitle => 'Commencer les courses maintenant ?';

  @override
  String get startShoppingConfirmBody =>
      'Votre partenaire recevra une notification indiquant que les courses ont commencé.';

  @override
  String get startShoppingConfirm => 'Oui, on commence';

  @override
  String get listRename => 'Renommer';

  @override
  String get listDelete => 'Supprimer la liste';

  @override
  String listDeleteConfirmTitle(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get listDeleteConfirmBody =>
      'La liste et ses articles seront supprimés pour vous deux.';

  @override
  String get listDeleted => 'Liste supprimée';

  @override
  String get listMenu => 'Options de la liste';

  @override
  String get itemDelete => 'Supprimer l\'article';

  @override
  String get signOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get signOutConfirmBody =>
      'Vous pourrez revenir quand vous voulez avec le même e-mail.';

  @override
  String signOutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications ne sont pas encore envoyées',
      one: 'Une modification n\'est pas encore envoyée',
    );
    return '$_temp0. Si vous vous déconnectez maintenant, elles seront perdues : attendez le retour d\'Internet.';
  }

  @override
  String get signOutConfirm => 'Oui, se déconnecter';

  @override
  String get unsavedTitle => 'Enregistrer les modifications ?';

  @override
  String get unsavedBody => 'Vous avez modifié la fiche sans enregistrer.';

  @override
  String get unsavedDiscard => 'Ne pas enregistrer';

  @override
  String get soundsSetting => 'Sons et vibrations';

  @override
  String get soundsSettingHint => 'Quand vous scannez un article au magasin';

  @override
  String get welcomeTitle => 'Votre foyer est prêt ! 🎉';

  @override
  String get welcomeBody =>
      'Dites-nous votre prénom et invitez votre partenaire pour faire les courses ensemble.';

  @override
  String get welcomeNameLabel => 'Quel est votre prénom ?';

  @override
  String get welcomeInvite => 'Inviter mon partenaire';

  @override
  String get welcomeLater => 'Plus tard';

  @override
  String get inviteShort => 'Inviter';

  @override
  String get saveItemError => 'Impossible d\'enregistrer l\'article, réessayez';

  @override
  String get createListError => 'Impossible de créer la liste, réessayez';

  @override
  String get quantityLess => 'Moins';

  @override
  String get quantityMore => 'Plus';

  @override
  String get itemMoreDetails => 'Plus de détails (marque, contenance, prix)';

  @override
  String get languageSetting => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get languageTunisian => 'تونسي';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get listSeparator => ', ';

  @override
  String get categoryFruits => 'Fruits';

  @override
  String get categoryLegumes => 'Légumes';

  @override
  String get categoryBoucherie => 'Boucherie';

  @override
  String get categoryPoissonnerie => 'Poissonnerie';

  @override
  String get categoryCremerie => 'Crèmerie';

  @override
  String get categoryBoulangerie => 'Boulangerie et pâtisserie';

  @override
  String get categoryEpicerie => 'Épicerie';

  @override
  String get categoryBoissons => 'Boissons';

  @override
  String get categorySurgeles => 'Surgelés';

  @override
  String get categoryHygiene => 'Hygiène et entretien';

  @override
  String get categoryBebe => 'Bébé';

  @override
  String get categoryOther => 'Autres';
}
