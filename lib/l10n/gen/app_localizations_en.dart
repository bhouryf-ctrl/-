// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'القضية';

  @override
  String get signInTitle => 'Welcome to Al-Qadhiya';

  @override
  String get signInSubtitle => 'Your shopping, together, without the hassle';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signUpButton => 'Create an account';

  @override
  String get switchToSignUp => 'No account yet? Create one';

  @override
  String get switchToSignIn => 'Already have an account? Sign in';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get emailInvalid => 'This email address isn\'t valid';

  @override
  String passwordTooShort(int min) {
    return 'The password must be at least $min characters';
  }

  @override
  String get authInvalidCredentials =>
      'Wrong email or password, please check and try again';

  @override
  String get authErrorGeneric => 'Something went wrong, please try again';

  @override
  String get checkEmailToConfirm =>
      'We sent you an email: confirm your account, then come back and sign in';

  @override
  String get backendNotConfigured =>
      'The app isn\'t connected to the server yet';

  @override
  String get householdTitle => 'Household';

  @override
  String get listsTitle => 'My lists';

  @override
  String get listsEmpty => 'You don\'t have any lists yet';

  @override
  String get newList => 'New list';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get accountSection => 'Account';

  @override
  String get signOut => 'Sign out';

  @override
  String get householdIntro =>
      'To get started, create your household or join one you\'ve been invited to';

  @override
  String get createHouseholdTitle => 'Create a household';

  @override
  String get householdNameLabel => 'Household name';

  @override
  String get householdNameHint => 'e.g. Sami & Meriem\'s home';

  @override
  String get createHouseholdButton => 'Create household';

  @override
  String get joinHouseholdTitle => 'Got an invitation?';

  @override
  String get inviteCodeLabel => 'Invitation code';

  @override
  String get inviteCodeInvalid => 'The code has 8 letters or digits';

  @override
  String get joinHouseholdButton => 'Join household';

  @override
  String get scanQrButton => 'Scan QR code';

  @override
  String get scanQrTitle => 'Point the camera at the QR code';

  @override
  String pendingInviteBanner(String code) {
    return 'You\'ve received an invitation with code $code';
  }

  @override
  String get householdAlreadyMember => 'You already belong to a household';

  @override
  String get inviteNotFound => 'We couldn\'t find this code, please check it';

  @override
  String get inviteUsed => 'This invitation has already been used';

  @override
  String get inviteExpired => 'This invitation has expired, ask for a new one';

  @override
  String get inviteTitle => 'Invite your partner';

  @override
  String inviteExplanation(String date) {
    return 'Have your partner scan the QR code or send them the link. The invitation is valid until $date.';
  }

  @override
  String get inviteShareButton => 'Send invitation';

  @override
  String inviteShareMessage(String code, String link) {
    return 'Come shop with me on Al-Qadhiya 🧺\nCode: $code\n$link';
  }

  @override
  String get inviteAction => 'Invite';

  @override
  String get newListTitle => 'New list';

  @override
  String get listTitleLabel => 'Give the list a name';

  @override
  String get listTitleHint => 'e.g. Saturday shopping';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get numberInvalid => 'Enter a valid number';

  @override
  String get listStatusDraft => 'In progress';

  @override
  String get listStatusSent => 'Sent';

  @override
  String get listStatusShopping => 'Shopping now';

  @override
  String get listStatusDone => 'Done';

  @override
  String get listEmptyItems => 'The list is empty, add a first item';

  @override
  String get addItem => 'Add item';

  @override
  String itemDeleted(String label) {
    return '$label removed';
  }

  @override
  String get itemSheetNew => 'New item';

  @override
  String get itemSheetEdit => 'Edit item';

  @override
  String get itemLabel => 'What are we buying?';

  @override
  String get itemLabelHint => 'e.g. tomatoes';

  @override
  String get itemBrand => 'Brand';

  @override
  String get itemVariant => 'Variant';

  @override
  String get itemVariantHint => 'e.g. unsalted, light';

  @override
  String get itemSize => 'Size';

  @override
  String get itemSizeHint => 'e.g. 1.5';

  @override
  String get itemSizeUnit => 'Size unit';

  @override
  String get itemSizeUnitHint => 'L, g, ml…';

  @override
  String get itemQuantity => 'Quantity';

  @override
  String get itemUnit => 'Unit';

  @override
  String get itemCategory => 'Aisle';

  @override
  String get itemCriteria => 'How do you want it?';

  @override
  String get itemCriteriaHint => 'e.g. nice red tomatoes, not too ripe';

  @override
  String get itemNote => 'Note';

  @override
  String get itemMaxPrice => 'Maximum price (in dinars)';

  @override
  String get itemSubstitution => 'If unavailable';

  @override
  String get itemPhoto => 'Photo';

  @override
  String get itemPhotoAdd => 'Add a photo';

  @override
  String get itemPhotoCamera => 'Take a photo';

  @override
  String get itemPhotoGallery => 'From gallery';

  @override
  String get itemPhotoRemove => 'Remove photo';

  @override
  String get itemSectionProduct => 'Product';

  @override
  String get itemSectionDetails => 'Details';

  @override
  String get unitKg => 'kg';

  @override
  String get unitG => 'g';

  @override
  String get unitPiece => 'pc';

  @override
  String get unitL => 'L';

  @override
  String get unitPack => 'pack';

  @override
  String get substitutionNone => 'Don\'t replace';

  @override
  String get substitutionSameBrand => 'Replace with the same brand';

  @override
  String get substitutionShopperChoice => 'Shopper\'s choice';

  @override
  String get uncategorized => 'No aisle';

  @override
  String get loadError => 'Couldn\'t load the information, please try again';

  @override
  String get retry => 'Retry';

  @override
  String get listsEmptyHint =>
      'Create your first list and send it to your partner';

  @override
  String get listEmptyItemsHint =>
      'Add what you need, your partner sees it live';

  @override
  String get addItemTitle => 'What do you want to add?';

  @override
  String get quickAddLabel => 'Type the item and quantity';

  @override
  String get quickAddHint => 'e.g. 5 tomatoes';

  @override
  String get quickAddButton => 'Add';

  @override
  String quickAdded(String label) {
    return 'Added: $label';
  }

  @override
  String get lookupByName => 'Search for the product';

  @override
  String get addByScan => 'Scan barcode';

  @override
  String get addByLink => 'Paste a product link';

  @override
  String get addByPhoto => 'Take a photo of the product';

  @override
  String get addByForm => 'Fill in the full form';

  @override
  String get linkDialogTitle => 'Product link';

  @override
  String get linkHint => 'https://…';

  @override
  String get linkInvalid => 'This link isn\'t valid';

  @override
  String get search => 'Search';

  @override
  String get proposalsTitle => 'Pick the product';

  @override
  String get proposalsLoading => 'Searching…';

  @override
  String get proposalPick => 'That\'s the one';

  @override
  String get proposalsMore => 'Show more';

  @override
  String get proposalsNone => 'No product found';

  @override
  String get proposalsManual => 'I\'ll type it myself';

  @override
  String get lookupNotFoundBarcode =>
      'Unknown barcode, fill in the form by hand';

  @override
  String get lookupBadLink => 'We couldn\'t read this link';

  @override
  String get lookupUnavailable =>
      'Search isn\'t available right now, continue by hand';

  @override
  String get lookupError => 'Something went wrong, please try again';

  @override
  String get scanBarcodeTitle => 'Point the camera at the barcode';

  @override
  String get unitToConfirm => 'Check the unit';

  @override
  String get productSourceOff => 'From Open Food Facts';

  @override
  String get productSourceWeb => 'From the web';

  @override
  String get productSourcePhoto => 'From the photo';

  @override
  String get productSourceManual => 'Entered by hand';

  @override
  String get addByVoice => 'Say it';

  @override
  String get voiceTitle => 'Say it';

  @override
  String get voiceIntro => 'Tap the mic and say what you want to buy';

  @override
  String get voiceExample =>
      'e.g. get me 5 kilos of tomatoes and a kilo of chicken';

  @override
  String get voiceStart => 'Start recording';

  @override
  String get voiceStop => 'Done';

  @override
  String get voiceListening => 'Listening…';

  @override
  String voiceSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get voiceProcessing => 'Working it out…';

  @override
  String get voiceHeard => 'What we heard';

  @override
  String get voiceAddAll => 'Add all';

  @override
  String get voiceRetry => 'Record again';

  @override
  String get voiceRemoveItem => 'Remove';

  @override
  String get voiceNoItems => 'We didn\'t catch anything, please try again';

  @override
  String get voiceNothingHeard =>
      'We didn\'t hear anything, hold the phone closer and try again';

  @override
  String get voiceUnavailable => 'Voice input isn\'t available right now';

  @override
  String get voiceError => 'Something went wrong, please try again';

  @override
  String get voiceMicDenied => 'Allow microphone access so we can hear you';

  @override
  String voiceAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added',
      one: '1 item added',
    );
    return '$_temp0';
  }

  @override
  String voiceEngineUsed(String engine) {
    return 'Understood with $engine';
  }

  @override
  String get settingsVoiceEngine => 'Voice engine';

  @override
  String get settingsVoiceEngineHint =>
      'Try both and keep the one that understands you best';

  @override
  String get engineGoogle => 'Google';

  @override
  String get engineOpenai => 'OpenAI';

  @override
  String get shoppingTitle => 'Shopping mode';

  @override
  String get shoppingStart => 'Start shopping';

  @override
  String get shoppingOpen => 'Back to shopping';

  @override
  String get shoppingRecap => 'See summary';

  @override
  String shoppingRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      zero: 'All done',
    );
    return '$_temp0';
  }

  @override
  String get shoppingScan => 'Scan';

  @override
  String get shoppingFinish => 'Finish shopping';

  @override
  String get shoppingFinishConfirmTitle => 'All done?';

  @override
  String shoppingFinishConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items aren\'t checked.',
      one: 'One item isn\'t checked.',
    );
    return '$_temp0 They\'ll be counted as unavailable.';
  }

  @override
  String get shoppingFinishConfirm => 'Yes, I\'m done';

  @override
  String get shoppingEmpty => 'The list is empty, nothing to buy';

  @override
  String get itemFound => 'Found it';

  @override
  String get itemMissing => 'Not found';

  @override
  String get itemBackToPending => 'Put back on the list';

  @override
  String get itemCheckByScan => 'Scan to check';

  @override
  String get itemStatusMissing => 'Unavailable';

  @override
  String get itemStatusFound => 'In the basket';

  @override
  String get verdictLookingUp => 'Checking the product…';

  @override
  String get verdictMatchTitle => 'That\'s it!';

  @override
  String get verdictMatchBody => 'Same product as on the list';

  @override
  String get verdictMatchAction => 'Put in the basket';

  @override
  String get verdictCloseTitle => 'Close, but not quite';

  @override
  String get verdictCloseBody =>
      'Same brand, but the size or variant is different';

  @override
  String get verdictDifferentTitle => 'Different product';

  @override
  String get verdictDifferentBody => 'This isn\'t the one on the list';

  @override
  String get verdictNotInList => 'Not on the list';

  @override
  String verdictExpected(String label) {
    return 'On the list: $label';
  }

  @override
  String verdictScanned(String product) {
    return 'In your hand: $product';
  }

  @override
  String get verdictUnknownProduct => 'Unknown product';

  @override
  String get verdictRescan => 'Scan again';

  @override
  String get verdictBack => 'Back';

  @override
  String get recapTitle => 'Shopping summary';

  @override
  String get recapThanks => 'Thank you, well done!';

  @override
  String get recapFound => 'Bought';

  @override
  String get recapSubstituted => 'Replaced';

  @override
  String get recapMissing => 'Unavailable';

  @override
  String get recapPending => 'Awaiting reply';

  @override
  String get recapBackToLists => 'Back to lists';

  @override
  String get sendList => 'Send list';

  @override
  String get listSentSnack => 'List sent';

  @override
  String get verdictPropose => 'Suggest as a replacement';

  @override
  String get substitutionSent => 'Replacement suggested, waiting for a reply';

  @override
  String get substitutionWaiting => 'Awaiting reply';

  @override
  String get detailPropose => 'Suggest a replacement';

  @override
  String get proposeTitle => 'Suggest a replacement';

  @override
  String proposeHint(String item) {
    return 'What did you find instead of $item?';
  }

  @override
  String get proposeLabel => 'Replacement';

  @override
  String get proposeAddPhoto => 'Take a photo';

  @override
  String get proposeChangePhoto => 'Change photo';

  @override
  String get proposeSend => 'Send';

  @override
  String get substitutionTitle => 'Replacement';

  @override
  String get substitutionAsked => 'On the list';

  @override
  String get substitutionProposed => 'Suggested replacement';

  @override
  String get substitutionAccept => 'Yes, take it';

  @override
  String get substitutionRefuse => 'No, skip it';

  @override
  String substitutionTimeLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes left to reply',
      one: '1 minute left to reply',
      zero: 'Less than a minute to reply',
    );
    return '$_temp0';
  }

  @override
  String substitutionRuleHint(String rule) {
    return 'If no reply: $rule';
  }

  @override
  String get substitutionAccepted => 'Replacement accepted';

  @override
  String get substitutionRefused => 'Replacement declined';

  @override
  String get substitutionAutoApplied =>
      'Time\'s up, the chosen rule was applied';

  @override
  String get substitutionAlreadyDecided =>
      'This replacement has already been answered';

  @override
  String get substitutionPendingPill => 'A replacement is waiting for you';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsHint =>
      'List sent, shopping started, replacement, shopping done';

  @override
  String get settingsNotificationsUnavailable =>
      'Notifications aren\'t available in this version yet';

  @override
  String get notificationsDenied =>
      'Notifications are blocked on this phone, you can turn them on in its settings';

  @override
  String get settingsSubstitutionDelay => 'Time to answer a replacement';

  @override
  String get settingsSubstitutionDelayHint =>
      'If you don\'t reply in time, the rule chosen for the item applies';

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
  String get pushOpen => 'View';

  @override
  String get pushListSentTitle => 'New list';

  @override
  String pushListSentBody(String title, String name) {
    return '$title — from $name';
  }

  @override
  String get pushShoppingStartedTitle => 'Shopping has started';

  @override
  String pushShoppingStartedBody(String title, String name) {
    return '$name is at the shop: $title';
  }

  @override
  String get pushSubstitutionTitle => 'A replacement?';

  @override
  String pushSubstitutionBody(String item, String proposal) {
    return 'No $item left. Get $proposal instead?';
  }

  @override
  String get pushShoppingDoneTitle => 'Shopping done';

  @override
  String pushShoppingDoneBody(String title) {
    return '$title — thank you! See the summary';
  }

  @override
  String get pushSomeone => 'Someone in the household';

  @override
  String get genericError => 'Something went wrong, please try again';

  @override
  String get offlineBanner =>
      'No Internet, we\'ll send everything once you\'re back online';

  @override
  String offlinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes not sent yet',
      one: '1 change not sent yet',
    );
    return '$_temp0';
  }

  @override
  String get offlineUnavailable =>
      'This needs Internet, try again once you\'re back online';

  @override
  String get addFromFavorites => 'Our usual buys';

  @override
  String get favoritesTitle => 'Our usual buys';

  @override
  String get favoritesEmpty => 'Nothing bought yet';

  @override
  String get favoritesEmptyHint =>
      'After a shopping trip, the items you bought will show up here';

  @override
  String favoriteAdded(String label) {
    return '$label added';
  }

  @override
  String get favoriteInList => 'Already on the list';

  @override
  String favoriteRemoved(String label) {
    return '$label removed from here';
  }

  @override
  String favoriteTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bought $count times',
      two: 'Bought twice',
      one: 'Bought once',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Undo';

  @override
  String get displayNameLabel => 'Your name';

  @override
  String get displayNameHint => 'So the household knows who sent what';

  @override
  String get displayNameEmpty => 'No name set';

  @override
  String get householdSection => 'Household';

  @override
  String get householdMembers => 'Household members';

  @override
  String memberYou(String name) {
    return '$name (you)';
  }

  @override
  String get memberUnnamed => 'No name';

  @override
  String get dataSection => 'Your data';

  @override
  String get exportData => 'Export your data';

  @override
  String get exportDataHint => 'A file with all your lists and items';

  @override
  String get exportSubject => 'My Al-Qadhiya data';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHint => 'Your account and name will be deleted';

  @override
  String get deleteConfirmTitle => 'Are you sure?';

  @override
  String get deleteConfirmBodyShared =>
      'Your account will be deleted. The household and lists stay for the other members.';

  @override
  String get deleteConfirmBodyAlone =>
      'You\'re alone in the household: the account, household, lists and photos will all be deleted.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get deleteFinalTitle => 'One last question';

  @override
  String get deleteFinalBody =>
      'This can\'t be undone. Delete the account now?';

  @override
  String get deleteFinalConfirm => 'Yes, delete';

  @override
  String get appSection => 'App';

  @override
  String get verdictTakeAnyway => 'Take it anyway';

  @override
  String get shoppingAllDone => 'Found everything, well done!';

  @override
  String get shoppingFinishShort => 'Finish';

  @override
  String get itemInBasket => 'In the basket';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordNeedEmail =>
      'Enter your email above and we\'ll send you a link';

  @override
  String get forgotPasswordSent =>
      'We sent you an email with a link to choose a new password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get newPasswordBody => 'Choose a new password for your account.';

  @override
  String get newPasswordSave => 'Save password';

  @override
  String get newPasswordSaved => 'Password changed';

  @override
  String get startShoppingConfirmTitle => 'Start shopping now?';

  @override
  String get startShoppingConfirmBody =>
      'Your partner will get a notification that shopping has started.';

  @override
  String get startShoppingConfirm => 'Yes, let\'s go';

  @override
  String get listRename => 'Rename';

  @override
  String get listDelete => 'Delete list';

  @override
  String listDeleteConfirmTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get listDeleteConfirmBody =>
      'The list and its items will be deleted for both of you.';

  @override
  String get listDeleted => 'List deleted';

  @override
  String get listMenu => 'List options';

  @override
  String get itemDelete => 'Delete item';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'You can come back anytime with the same email.';

  @override
  String signOutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes haven\'t been sent yet',
      one: 'One change hasn\'t been sent yet',
    );
    return '$_temp0. If you sign out now they\'ll be lost, so wait until you\'re back online.';
  }

  @override
  String get signOutConfirm => 'Yes, sign out';

  @override
  String get unsavedTitle => 'Save changes?';

  @override
  String get unsavedBody => 'You changed this item without saving.';

  @override
  String get unsavedDiscard => 'Don\'t save';

  @override
  String get soundsSetting => 'Sounds and vibration';

  @override
  String get soundsSettingHint => 'When you scan an item at the shop';

  @override
  String get welcomeTitle => 'Your household is ready! 🎉';

  @override
  String get welcomeBody =>
      'Tell us your name and invite your partner to shop together.';

  @override
  String get welcomeNameLabel => 'What\'s your name?';

  @override
  String get welcomeInvite => 'Invite my partner';

  @override
  String get welcomeLater => 'Later';

  @override
  String get inviteShort => 'Invite';

  @override
  String get saveItemError => 'Couldn\'t save the item, please try again';

  @override
  String get createListError => 'Couldn\'t create the list, please try again';

  @override
  String get quantityLess => 'Less';

  @override
  String get quantityMore => 'More';

  @override
  String get itemMoreDetails => 'More details (brand, size, price)';

  @override
  String get languageSetting => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get languageTunisian => 'تونسي';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get listSeparator => ', ';

  @override
  String get categoryFruits => 'Fruit';

  @override
  String get categoryLegumes => 'Vegetables';

  @override
  String get categoryBoucherie => 'Butcher';

  @override
  String get categoryPoissonnerie => 'Fish';

  @override
  String get categoryCremerie => 'Dairy';

  @override
  String get categoryBoulangerie => 'Bakery and pastries';

  @override
  String get categoryEpicerie => 'Pantry';

  @override
  String get categoryBoissons => 'Drinks';

  @override
  String get categorySurgeles => 'Frozen';

  @override
  String get categoryHygiene => 'Hygiene and cleaning';

  @override
  String get categoryBebe => 'Baby';

  @override
  String get categoryOther => 'Other';
}
