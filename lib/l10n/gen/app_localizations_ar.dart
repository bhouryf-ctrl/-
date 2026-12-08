// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'القضية';

  @override
  String get signInTitle => 'مرحبا بيك في القضية';

  @override
  String get signInSubtitle => 'القضية متاعكم مع بعضكم، من غير تعب';

  @override
  String get emailLabel => 'الإيميل';

  @override
  String get passwordLabel => 'كلمة السر';

  @override
  String get signInButton => 'أدخل';

  @override
  String get signUpButton => 'اعمل حساب جديد';

  @override
  String get switchToSignUp => 'ما عندكش حساب؟ اعمل واحد';

  @override
  String get switchToSignIn => 'عندك حساب؟ أدخل';

  @override
  String get orDivider => 'ولّا';

  @override
  String get continueWithApple => 'كمّل بـ Apple';

  @override
  String get continueWithGoogle => 'كمّل بـ Google';

  @override
  String get emailInvalid => 'الإيميل هذا موش صحيح';

  @override
  String passwordTooShort(int min) {
    return 'كلمة السر لازم فيها $min حروف على الأقل';
  }

  @override
  String get authInvalidCredentials =>
      'الإيميل ولّا كلمة السر موش صحاح، عاود ثبّت';

  @override
  String get authErrorGeneric => 'صارت مشكلة صغيرة، عاود جرّب';

  @override
  String get checkEmailToConfirm => 'بعثنالك إيميل، أكّد منّو حسابك وارجع أدخل';

  @override
  String get backendNotConfigured => 'التطبيق مازال موش مربوط بالسرفور';

  @override
  String get householdTitle => 'الدار';

  @override
  String get listsTitle => 'الليستات متاعي';

  @override
  String get listsEmpty => 'ما عندك حتى ليستة توّا';

  @override
  String get newList => 'ليستة جديدة';

  @override
  String get comingSoon => 'جاية قريب';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get accountSection => 'الحساب';

  @override
  String get signOut => 'أخرج من الحساب';

  @override
  String get householdIntro =>
      'باش تبداو، اعمل داركم ولّا ادخل لدار عندك فيها دعوة';

  @override
  String get createHouseholdTitle => 'اعمل دار جديدة';

  @override
  String get householdNameLabel => 'إسم الدار';

  @override
  String get householdNameHint => 'مثلا: دار سامي و مريم';

  @override
  String get createHouseholdButton => 'اعمل الدار';

  @override
  String get joinHouseholdTitle => 'عندك دعوة؟';

  @override
  String get inviteCodeLabel => 'كود الدعوة';

  @override
  String get inviteCodeInvalid => 'الكود فيه 8 حروف ولّا أرقام';

  @override
  String get joinHouseholdButton => 'ادخل للدار';

  @override
  String get scanQrButton => 'سكاني الـ QR';

  @override
  String get scanQrTitle => 'وجّه الكاميرا على الـ QR';

  @override
  String pendingInviteBanner(String code) {
    return 'وصلتك دعوة بالكود $code';
  }

  @override
  String get householdAlreadyMember => 'راك عندك دار ديجا';

  @override
  String get inviteNotFound => 'الكود هذا ما لقيناهش، ثبّت فيه';

  @override
  String get inviteUsed => 'الدعوة هذي تستعملت قبل';

  @override
  String get inviteExpired => 'الدعوة هذي فاتت مدّتها، اطلب وحدة جديدة';

  @override
  String get inviteTitle => 'استدعي شريكك';

  @override
  String inviteExplanation(String date) {
    return 'خلّي شريكك يسكاني الـ QR ولّا ابعثلو الرابط. الدعوة صالحة لين $date.';
  }

  @override
  String get inviteShareButton => 'ابعث الدعوة';

  @override
  String inviteShareMessage(String code, String link) {
    return 'تعال نقضيو مع بعضنا في القضية 🧺\nالكود: $code\n$link';
  }

  @override
  String get inviteAction => 'استدعي';

  @override
  String get newListTitle => 'ليستة جديدة';

  @override
  String get listTitleLabel => 'اسم الليستة';

  @override
  String get listTitleHint => 'مثلا: قضية السبت';

  @override
  String get create => 'اعمل';

  @override
  String get cancel => 'بطّل';

  @override
  String get save => 'سجّل';

  @override
  String get delete => 'احذف';

  @override
  String get fieldRequired => 'لازم تعمّر هذي';

  @override
  String get numberInvalid => 'اكتب رقم صحيح';

  @override
  String get listStatusDraft => 'تتحضّر';

  @override
  String get listStatusSent => 'تبعثت';

  @override
  String get listStatusShopping => 'القضية بدات';

  @override
  String get listStatusDone => 'تقضّات';

  @override
  String get listEmptyItems => 'الليستة فارغة، زيد أول حاجة';

  @override
  String get addItem => 'زيد حاجة';

  @override
  String itemDeleted(String label) {
    return '$label تنحّات';
  }

  @override
  String get itemSheetNew => 'حاجة جديدة';

  @override
  String get itemSheetEdit => 'بدّل الحاجة';

  @override
  String get itemLabel => 'شنوّة نشريو؟';

  @override
  String get itemLabelHint => 'مثلا: طماطم';

  @override
  String get itemBrand => 'الماركة';

  @override
  String get itemVariant => 'النوع';

  @override
  String get itemVariantHint => 'مثلا: بلا ملح، light';

  @override
  String get itemSize => 'الحجم';

  @override
  String get itemSizeHint => 'مثلا: 1.5';

  @override
  String get itemSizeUnit => 'وحدة الحجم';

  @override
  String get itemSizeUnitHint => 'L، g، ml…';

  @override
  String get itemQuantity => 'قدّاش';

  @override
  String get itemUnit => 'الوحدة';

  @override
  String get itemCategory => 'القسم';

  @override
  String get itemCriteria => 'كيفاش تحبّها؟';

  @override
  String get itemCriteriaHint => 'مثلا: طماطم حمراء، موش برشا طايبة';

  @override
  String get itemNote => 'ملاحظة';

  @override
  String get itemMaxPrice => 'أكثر سوم (بالدينار)';

  @override
  String get itemSubstitution => 'كان ما لقاهاش';

  @override
  String get itemPhoto => 'تصويرة';

  @override
  String get itemPhotoAdd => 'زيد تصويرة';

  @override
  String get itemPhotoCamera => 'صوّر';

  @override
  String get itemPhotoGallery => 'من التصاور';

  @override
  String get itemPhotoRemove => 'نحّي التصويرة';

  @override
  String get itemSectionProduct => 'المنتوج';

  @override
  String get itemSectionDetails => 'التفاصيل';

  @override
  String get unitKg => 'كيلو';

  @override
  String get unitG => 'غرام';

  @override
  String get unitPiece => 'حبّة';

  @override
  String get unitL => 'لتر';

  @override
  String get unitPack => 'باكو';

  @override
  String get substitutionNone => 'ما تبدّلهاش';

  @override
  String get substitutionSameBrand => 'بدّل بنفس الماركة';

  @override
  String get substitutionShopperChoice => 'على ذوقك';

  @override
  String get uncategorized => 'بلا قسم';

  @override
  String get loadError => 'ما نجمناش نجيبو المعلومات، عاود جرّب';

  @override
  String get retry => 'عاود';

  @override
  String get listsEmptyHint => 'اعمل أول ليستة وابعثها لشريكك';

  @override
  String get listEmptyItemsHint => 'زيد اللي تحتاجو، شريكك يشوفو في نفس الوقت';

  @override
  String get addItemTitle => 'شنوّة تحب تزيد؟';

  @override
  String get quickAddLabel => 'اكتب الحاجة والكمية';

  @override
  String get quickAddHint => 'مثلاً: 5 كعبات طماطم';

  @override
  String get quickAddButton => 'زيد';

  @override
  String quickAdded(String label) {
    return 'تزادت: $label';
  }

  @override
  String get lookupByName => 'لوّج على المنتوج';

  @override
  String get addByScan => 'سكاني الكود-بار';

  @override
  String get addByLink => 'حط لينك متاع منتوج';

  @override
  String get addByPhoto => 'صوّر المنتوج';

  @override
  String get addByForm => 'اكتب الفيشة كاملة';

  @override
  String get linkDialogTitle => 'لينك المنتوج';

  @override
  String get linkHint => 'https://…';

  @override
  String get linkInvalid => 'اللينك موش صحيح';

  @override
  String get search => 'لوّج';

  @override
  String get proposalsTitle => 'اختار المنتوج';

  @override
  String get proposalsLoading => 'قاعدين نلوّجو…';

  @override
  String get proposalPick => 'هذا هو';

  @override
  String get proposalsMore => 'ورّيني أخرين';

  @override
  String get proposalsNone => 'ما لقينا حتى منتوج';

  @override
  String get proposalsManual => 'نكتبو بيدي';

  @override
  String get lookupNotFoundBarcode => 'الكود هذا موش معروف، كمّل الفيشة بيدك';

  @override
  String get lookupBadLink => 'اللينك هذا ما نجمناش نقراوه';

  @override
  String get lookupUnavailable => 'اللوج موش متوفّر توّا، كمّل بيدك';

  @override
  String get lookupError => 'صار مشكل، عاود جرّب';

  @override
  String get scanBarcodeTitle => 'وجّه الكاميرا على الكود-بار';

  @override
  String get unitToConfirm => 'ثبّت فالوحدة';

  @override
  String get productSourceOff => 'من Open Food Facts';

  @override
  String get productSourceWeb => 'من الويب';

  @override
  String get productSourcePhoto => 'من التصويرة';

  @override
  String get productSourceManual => 'مكتوب باليد';

  @override
  String get addByVoice => 'قول بصوتك';

  @override
  String get voiceTitle => 'قول بصوتك';

  @override
  String get voiceIntro => 'اضغط على الميكرو وقول شنوّة تحب تشري';

  @override
  String get voiceExample => 'مثلاً: نحبك تشري لي 5 كيلو طماطم و كيلو دجاج';

  @override
  String get voiceStart => 'ابدا التسجيل';

  @override
  String get voiceStop => 'وفّا';

  @override
  String get voiceListening => 'نسمع فيك…';

  @override
  String voiceSeconds(int seconds) {
    return '$seconds ثانية';
  }

  @override
  String get voiceProcessing => 'قاعدين نفهمو…';

  @override
  String get voiceHeard => 'سمعنا';

  @override
  String get voiceAddAll => 'زيد الكل';

  @override
  String get voiceRetry => 'عاود سجّل';

  @override
  String get voiceRemoveItem => 'نحّي';

  @override
  String get voiceNoItems => 'ما فهمناش حتى حاجة، عاود قول';

  @override
  String get voiceNothingHeard => 'ما سمعنا شي، قرّب التليفون وعاود';

  @override
  String get voiceUnavailable => 'الصوت موش متوفّر توّا';

  @override
  String get voiceError => 'صار مشكل، عاود جرّب';

  @override
  String get voiceMicDenied => 'لازم تعطي الإذن للميكرو باش نسمعوك';

  @override
  String voiceAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تزادو $count حوايج',
      one: 'تزادت حاجة',
    );
    return '$_temp0';
  }

  @override
  String voiceEngineUsed(String engine) {
    return 'فهمناك بـ $engine';
  }

  @override
  String get settingsVoiceEngine => 'محرّك الصوت';

  @override
  String get settingsVoiceEngineHint => 'جرّب الزوز واختار اللي يفهمك خير';

  @override
  String get engineGoogle => 'Google';

  @override
  String get engineOpenai => 'OpenAI';

  @override
  String get shoppingTitle => 'مود القضية';

  @override
  String get shoppingStart => 'ابدا القضية';

  @override
  String get shoppingOpen => 'ارجع للقضية';

  @override
  String get shoppingRecap => 'شوف الملخّص';

  @override
  String shoppingRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count',
      zero: 'كمّلت الكل',
    );
    return '$_temp0';
  }

  @override
  String get shoppingScan => 'سكاني';

  @override
  String get shoppingFinish => 'كمّلت القضية';

  @override
  String get shoppingFinishConfirmTitle => 'كمّلت؟';

  @override
  String shoppingFinishConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقيين $count حوايج ما تعلّموش.',
      one: 'باقية حاجة وحدة ما تعلّمتش.',
    );
    return '$_temp0 يتحسبو اللي ما تلقاوش.';
  }

  @override
  String get shoppingFinishConfirm => 'إيه، كمّلت';

  @override
  String get shoppingEmpty => 'الليستة فارغة، ما فماش شنوّة تشري';

  @override
  String get itemFound => 'لقيتها';

  @override
  String get itemMissing => 'ما لقيتهاش';

  @override
  String get itemBackToPending => 'رجّعها للّيستة';

  @override
  String get itemCheckByScan => 'سكاني باش نتأكّد';

  @override
  String get itemStatusMissing => 'ما تلقاتش';

  @override
  String get itemStatusFound => 'في القفّة';

  @override
  String get verdictLookingUp => 'نثبّتو في المنتوج…';

  @override
  String get verdictMatchTitle => 'هي هي!';

  @override
  String get verdictMatchBody => 'نفس المنتوج اللي في الليستة';

  @override
  String get verdictMatchAction => 'حطّها في القفّة';

  @override
  String get verdictCloseTitle => 'قريبة، أما موش بالضبط';

  @override
  String get verdictCloseBody => 'نفس الماركة، أما الحجم ولا النوع موش كيف كيف';

  @override
  String get verdictDifferentTitle => 'منتوج آخر';

  @override
  String get verdictDifferentBody => 'هذا موش اللي في الليستة';

  @override
  String get verdictNotInList => 'ما لقيناهوش في الليستة';

  @override
  String verdictExpected(String label) {
    return 'في الليستة: $label';
  }

  @override
  String verdictScanned(String product) {
    return 'اللي في يدّك: $product';
  }

  @override
  String get verdictUnknownProduct => 'منتوج موش معروف';

  @override
  String get verdictRescan => 'عاود سكاني';

  @override
  String get verdictBack => 'رجوع';

  @override
  String get recapTitle => 'ملخّص القضية';

  @override
  String get recapThanks => 'يعطيك الصحة!';

  @override
  String get recapFound => 'تشرات';

  @override
  String get recapSubstituted => 'تبدّلت';

  @override
  String get recapMissing => 'ما تلقاتش';

  @override
  String get recapPending => 'تستنّى في الجواب';

  @override
  String get recapBackToLists => 'رجوع للّيستات';

  @override
  String get sendList => 'ابعث الليستة';

  @override
  String get listSentSnack => 'الليستة تبعثت';

  @override
  String get verdictPropose => 'ابعثها كبديل';

  @override
  String get substitutionSent => 'بعثنا البديل، نستنّاو الجواب';

  @override
  String get substitutionWaiting => 'تستنّى في الجواب';

  @override
  String get detailPropose => 'اقترح بديل';

  @override
  String get proposeTitle => 'اقترح بديل';

  @override
  String proposeHint(String item) {
    return 'شنوّة لقيت في عوض $item؟';
  }

  @override
  String get proposeLabel => 'البديل';

  @override
  String get proposeAddPhoto => 'صوّرو';

  @override
  String get proposeChangePhoto => 'بدّل التصويرة';

  @override
  String get proposeSend => 'ابعث';

  @override
  String get substitutionTitle => 'بديل';

  @override
  String get substitutionAsked => 'اللي في الليستة';

  @override
  String get substitutionProposed => 'البديل اللي جابو';

  @override
  String get substitutionAccept => 'إيه، خوذها';

  @override
  String get substitutionRefuse => 'لا، خلّيها';

  @override
  String substitutionTimeLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'باقي $minutes دقيقة باش تجاوب',
      few: 'باقي $minutes دقايق باش تجاوب',
      two: 'باقي دقيقتين باش تجاوب',
      one: 'باقي دقيقة باش تجاوب',
      zero: 'أقل من دقيقة باش تجاوب',
    );
    return '$_temp0';
  }

  @override
  String substitutionRuleHint(String rule) {
    return 'كان ما جاوبتش: $rule';
  }

  @override
  String get substitutionAccepted => 'البديل تقبل';

  @override
  String get substitutionRefused => 'البديل ما تقبلش';

  @override
  String get substitutionAutoApplied => 'الوقت فات، البديل تقبل حسب القاعدة';

  @override
  String get substitutionAlreadyDecided => 'البديل هذا تجاوب عليه قبل';

  @override
  String get substitutionPendingPill => 'بديل يستنّى فيك';

  @override
  String get settingsNotifications => 'التنبيهات';

  @override
  String get settingsNotificationsHint =>
      'ليستة تبعثت، قضية بدات، بديل، قضية كملت';

  @override
  String get settingsNotificationsUnavailable =>
      'التنبيهات مازالت موش مربوطة في النسخة هاذي';

  @override
  String get notificationsDenied =>
      'التنبيهات مسكّرة في التليفون، تنجم تحلّها من الإعدادات';

  @override
  String get settingsSubstitutionDelay => 'وقت الجواب على البديل';

  @override
  String get settingsSubstitutionDelayHint =>
      'كان ما جاوبتش في الوقت، تتطبّق القاعدة اللي اخترتها للحاجة';

  @override
  String delayOption(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقيقة',
      few: '$minutes دقايق',
      two: 'دقيقتين',
    );
    return '$_temp0';
  }

  @override
  String get pushOpen => 'شوف';

  @override
  String get pushListSentTitle => 'ليستة جديدة';

  @override
  String pushListSentBody(String title, String name) {
    return '$title — من عند $name';
  }

  @override
  String get pushShoppingStartedTitle => 'القضية بدات';

  @override
  String pushShoppingStartedBody(String title, String name) {
    return '$name في الحانوت توّا: $title';
  }

  @override
  String get pushSubstitutionTitle => 'تحب بديل؟';

  @override
  String pushSubstitutionBody(String item, String proposal) {
    return 'ما فماش $item. نجيبو $proposal؟';
  }

  @override
  String get pushShoppingDoneTitle => 'القضية كملت';

  @override
  String pushShoppingDoneBody(String title) {
    return '$title — يعطيكم الصحة! شوف الملخّص';
  }

  @override
  String get pushSomeone => 'حد من الدار';

  @override
  String get genericError => 'صار مشكل، عاود جرّب';

  @override
  String get offlineBanner => 'ما فماش إنترنت، نبعثو كي ترجع';

  @override
  String offlinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حاجة مازالو ما تبعثوش',
      few: '$count حاجات مازالو ما تبعثوش',
      two: 'زوز حاجات مازالو ما تبعثوش',
      one: 'حاجة وحدة مازالت ما تبعثتش',
    );
    return '$_temp0';
  }

  @override
  String get offlineUnavailable =>
      'هاذي يلزمها إنترنت، جرّبها كي ترجع الكونكسيون';

  @override
  String get addFromFavorites => 'اللي نشريو ديما';

  @override
  String get favoritesTitle => 'اللي نشريو ديما';

  @override
  String get favoritesEmpty => 'مازال ما شرينا حتى شي';

  @override
  String get favoritesEmptyHint =>
      'كي تكمّل قضية، الحاجات اللي تشرات يظهرو هوني';

  @override
  String favoriteAdded(String label) {
    return '$label تزادت';
  }

  @override
  String get favoriteInList => 'موجودة في الليستة';

  @override
  String favoriteRemoved(String label) {
    return '$label تنحّات من هوني';
  }

  @override
  String favoriteTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تشرات $count مرّة',
      few: 'تشرات $count مرّات',
      two: 'تشرات مرّتين',
      one: 'تشرات مرّة',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'رجّع';

  @override
  String get displayNameLabel => 'إسمك';

  @override
  String get displayNameHint => 'باش يعرفو في الدار شكون بعث';

  @override
  String get displayNameEmpty => 'ما عطيتش إسمك';

  @override
  String get householdSection => 'الدار';

  @override
  String get householdMembers => 'اللي في الدار';

  @override
  String memberYou(String name) {
    return '$name (إنت)';
  }

  @override
  String get memberUnnamed => 'بلا إسم';

  @override
  String get dataSection => 'المعطيات متاعك';

  @override
  String get exportData => 'خوذ نسخة من المعطيات متاعك';

  @override
  String get exportDataHint => 'ملف فيه الليستات والحاجات الكل';

  @override
  String get exportSubject => 'المعطيات متاعي في القضية';

  @override
  String get deleteAccount => 'فسّخ الحساب';

  @override
  String get deleteAccountHint => 'الحساب والإسم متاعك يتفسخو';

  @override
  String get deleteConfirmTitle => 'متأكّد؟';

  @override
  String get deleteConfirmBodyShared =>
      'الحساب متاعك يتفسخ. الدار والليستات يقعدو للّي معاك.';

  @override
  String get deleteConfirmBodyAlone =>
      'إنت وحدك في الدار: الحساب، الدار، الليستات والتصاور الكل يتفسخو.';

  @override
  String get continueLabel => 'كمّل';

  @override
  String get deleteFinalTitle => 'آخر سؤال';

  @override
  String get deleteFinalBody => 'ما تنجمش ترجّعو بعد. نفسخو الحساب توّا؟';

  @override
  String get deleteFinalConfirm => 'إيه، فسّخ';

  @override
  String get appSection => 'التطبيق';

  @override
  String get verdictTakeAnyway => 'نخوذها هكا';

  @override
  String get shoppingAllDone => 'لقيت كل شي، يعطيك الصحة!';

  @override
  String get shoppingFinishShort => 'كمّلت';

  @override
  String get itemInBasket => 'في القفّة';

  @override
  String get forgotPassword => 'نسيت كلمة السر؟';

  @override
  String get forgotPasswordNeedEmail =>
      'اكتب الإيميل متاعك الفوق، ونبعثولك رابط';

  @override
  String get forgotPasswordSent =>
      'بعثنالك إيميل فيه رابط باش تختار كلمة سر جديدة';

  @override
  String get showPassword => 'ورّي كلمة السر';

  @override
  String get hidePassword => 'خبّي كلمة السر';

  @override
  String get newPasswordTitle => 'كلمة سر جديدة';

  @override
  String get newPasswordBody => 'اختار كلمة سر جديدة للحساب متاعك.';

  @override
  String get newPasswordSave => 'سجّل كلمة السر';

  @override
  String get newPasswordSaved => 'تبدّلت كلمة السر';

  @override
  String get startShoppingConfirmTitle => 'تبدا القضية توّا؟';

  @override
  String get startShoppingConfirmBody =>
      'شريكك باش يوصلو تنبيه إلّي القضية بدات.';

  @override
  String get startShoppingConfirm => 'إيه، نبدا';

  @override
  String get listRename => 'بدّل الإسم';

  @override
  String get listDelete => 'احذف الليستة';

  @override
  String listDeleteConfirmTitle(String title) {
    return 'تحذف «$title»؟';
  }

  @override
  String get listDeleteConfirmBody =>
      'الليستة والحوايج اللي فيها يتنحّاو عندكم الزوز.';

  @override
  String get listDeleted => 'الليستة تنحّات';

  @override
  String get listMenu => 'خيارات الليستة';

  @override
  String get itemDelete => 'احذف الحاجة';

  @override
  String get signOutConfirmTitle => 'تخرج من الحساب؟';

  @override
  String get signOutConfirmBody => 'تنجم ترجع وقتلّي تحب بنفس الإيميل.';

  @override
  String signOutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فمّا $count حوايج مازالو ما تبعثوش',
      one: 'فمّا حاجة وحدة مازالت ما تبعثتش',
    );
    return '$_temp0. كان تخرج توّا يضيعو، استنّى حتى يرجع الإنترنت.';
  }

  @override
  String get signOutConfirm => 'إيه، نخرج';

  @override
  String get unsavedTitle => 'تحب تسجّل؟';

  @override
  String get unsavedBody => 'بدّلت حوايج في الفيشة وما سجّلتهمش.';

  @override
  String get unsavedDiscard => 'ما تسجّلش';

  @override
  String get soundsSetting => 'الصوت والرعشة';

  @override
  String get soundsSettingHint => 'كي تسكاني حاجة في الحانوت';

  @override
  String get welcomeTitle => 'داركم واجدة! 🎉';

  @override
  String get welcomeBody => 'قلّنا إسمك واستدعي شريكك باش تقضيو مع بعضكم.';

  @override
  String get welcomeNameLabel => 'شنوّة إسمك؟';

  @override
  String get welcomeInvite => 'استدعي شريكك';

  @override
  String get welcomeLater => 'من بعد';

  @override
  String get inviteShort => 'استدعي';

  @override
  String get saveItemError => 'ما نجمناش نسجّلو الحاجة، عاود جرّب';

  @override
  String get createListError => 'ما نجمناش نعملو الليستة، عاود جرّب';

  @override
  String get quantityLess => 'نقّص';

  @override
  String get quantityMore => 'زيد';

  @override
  String get itemMoreDetails => 'تفاصيل أخرى (الماركة، الحجم، السوم)';

  @override
  String get languageSetting => 'اللغة';

  @override
  String get languageSystem => 'لغة التليفون';

  @override
  String get languageTunisian => 'تونسي';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get listSeparator => '، ';

  @override
  String get categoryFruits => 'غلة';

  @override
  String get categoryLegumes => 'خضرة';

  @override
  String get categoryBoucherie => 'جزار';

  @override
  String get categoryPoissonnerie => 'حوت';

  @override
  String get categoryCremerie => 'حليب و مشتقاتو';

  @override
  String get categoryBoulangerie => 'خبز و مرطبات';

  @override
  String get categoryEpicerie => 'عطرية';

  @override
  String get categoryBoissons => 'مشروبات';

  @override
  String get categorySurgeles => 'مجمّد';

  @override
  String get categoryHygiene => 'نظافة و تنظيف';

  @override
  String get categoryBebe => 'صغار';

  @override
  String get categoryOther => 'حاجات أخرى';
}
