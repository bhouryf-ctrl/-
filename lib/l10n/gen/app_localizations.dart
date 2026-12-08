import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// Nom de l'application
  ///
  /// In ar, this message translates to:
  /// **'القضية'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In ar, this message translates to:
  /// **'مرحبا بيك في القضية'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'القضية متاعكم مع بعضكم، من غير تعب'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In ar, this message translates to:
  /// **'أدخل'**
  String get signInButton;

  /// No description provided for @signUpButton.
  ///
  /// In ar, this message translates to:
  /// **'اعمل حساب جديد'**
  String get signUpButton;

  /// No description provided for @switchToSignUp.
  ///
  /// In ar, this message translates to:
  /// **'ما عندكش حساب؟ اعمل واحد'**
  String get switchToSignUp;

  /// No description provided for @switchToSignIn.
  ///
  /// In ar, this message translates to:
  /// **'عندك حساب؟ أدخل'**
  String get switchToSignIn;

  /// No description provided for @orDivider.
  ///
  /// In ar, this message translates to:
  /// **'ولّا'**
  String get orDivider;

  /// No description provided for @continueWithApple.
  ///
  /// In ar, this message translates to:
  /// **'كمّل بـ Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In ar, this message translates to:
  /// **'كمّل بـ Google'**
  String get continueWithGoogle;

  /// No description provided for @emailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل هذا موش صحيح'**
  String get emailInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر لازم فيها {min} حروف على الأقل'**
  String passwordTooShort(int min);

  /// No description provided for @authInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل ولّا كلمة السر موش صحاح، عاود ثبّت'**
  String get authInvalidCredentials;

  /// No description provided for @authErrorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'صارت مشكلة صغيرة، عاود جرّب'**
  String get authErrorGeneric;

  /// No description provided for @checkEmailToConfirm.
  ///
  /// In ar, this message translates to:
  /// **'بعثنالك إيميل، أكّد منّو حسابك وارجع أدخل'**
  String get checkEmailToConfirm;

  /// No description provided for @backendNotConfigured.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق مازال موش مربوط بالسرفور'**
  String get backendNotConfigured;

  /// No description provided for @householdTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدار'**
  String get householdTitle;

  /// No description provided for @listsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الليستات متاعي'**
  String get listsTitle;

  /// No description provided for @listsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك حتى ليستة توّا'**
  String get listsEmpty;

  /// No description provided for @newList.
  ///
  /// In ar, this message translates to:
  /// **'ليستة جديدة'**
  String get newList;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'جاية قريب'**
  String get comingSoon;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @accountSection.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get accountSection;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'أخرج من الحساب'**
  String get signOut;

  /// No description provided for @householdIntro.
  ///
  /// In ar, this message translates to:
  /// **'باش تبداو، اعمل داركم ولّا ادخل لدار عندك فيها دعوة'**
  String get householdIntro;

  /// No description provided for @createHouseholdTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعمل دار جديدة'**
  String get createHouseholdTitle;

  /// No description provided for @householdNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'إسم الدار'**
  String get householdNameLabel;

  /// No description provided for @householdNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلا: دار سامي و مريم'**
  String get householdNameHint;

  /// No description provided for @createHouseholdButton.
  ///
  /// In ar, this message translates to:
  /// **'اعمل الدار'**
  String get createHouseholdButton;

  /// No description provided for @joinHouseholdTitle.
  ///
  /// In ar, this message translates to:
  /// **'عندك دعوة؟'**
  String get joinHouseholdTitle;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود الدعوة'**
  String get inviteCodeLabel;

  /// No description provided for @inviteCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الكود فيه 8 حروف ولّا أرقام'**
  String get inviteCodeInvalid;

  /// No description provided for @joinHouseholdButton.
  ///
  /// In ar, this message translates to:
  /// **'ادخل للدار'**
  String get joinHouseholdButton;

  /// No description provided for @scanQrButton.
  ///
  /// In ar, this message translates to:
  /// **'سكاني الـ QR'**
  String get scanQrButton;

  /// No description provided for @scanQrTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا على الـ QR'**
  String get scanQrTitle;

  /// No description provided for @pendingInviteBanner.
  ///
  /// In ar, this message translates to:
  /// **'وصلتك دعوة بالكود {code}'**
  String pendingInviteBanner(String code);

  /// No description provided for @householdAlreadyMember.
  ///
  /// In ar, this message translates to:
  /// **'راك عندك دار ديجا'**
  String get householdAlreadyMember;

  /// No description provided for @inviteNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الكود هذا ما لقيناهش، ثبّت فيه'**
  String get inviteNotFound;

  /// No description provided for @inviteUsed.
  ///
  /// In ar, this message translates to:
  /// **'الدعوة هذي تستعملت قبل'**
  String get inviteUsed;

  /// No description provided for @inviteExpired.
  ///
  /// In ar, this message translates to:
  /// **'الدعوة هذي فاتت مدّتها، اطلب وحدة جديدة'**
  String get inviteExpired;

  /// No description provided for @inviteTitle.
  ///
  /// In ar, this message translates to:
  /// **'استدعي شريكك'**
  String get inviteTitle;

  /// No description provided for @inviteExplanation.
  ///
  /// In ar, this message translates to:
  /// **'خلّي شريكك يسكاني الـ QR ولّا ابعثلو الرابط. الدعوة صالحة لين {date}.'**
  String inviteExplanation(String date);

  /// No description provided for @inviteShareButton.
  ///
  /// In ar, this message translates to:
  /// **'ابعث الدعوة'**
  String get inviteShareButton;

  /// No description provided for @inviteShareMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعال نقضيو مع بعضنا في القضية 🧺\nالكود: {code}\n{link}'**
  String inviteShareMessage(String code, String link);

  /// No description provided for @inviteAction.
  ///
  /// In ar, this message translates to:
  /// **'استدعي'**
  String get inviteAction;

  /// No description provided for @newListTitle.
  ///
  /// In ar, this message translates to:
  /// **'ليستة جديدة'**
  String get newListTitle;

  /// No description provided for @listTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الليستة'**
  String get listTitleLabel;

  /// No description provided for @listTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلا: قضية السبت'**
  String get listTitleHint;

  /// No description provided for @create.
  ///
  /// In ar, this message translates to:
  /// **'اعمل'**
  String get create;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'بطّل'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'سجّل'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get delete;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'لازم تعمّر هذي'**
  String get fieldRequired;

  /// No description provided for @numberInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم صحيح'**
  String get numberInvalid;

  /// No description provided for @listStatusDraft.
  ///
  /// In ar, this message translates to:
  /// **'تتحضّر'**
  String get listStatusDraft;

  /// No description provided for @listStatusSent.
  ///
  /// In ar, this message translates to:
  /// **'تبعثت'**
  String get listStatusSent;

  /// No description provided for @listStatusShopping.
  ///
  /// In ar, this message translates to:
  /// **'القضية بدات'**
  String get listStatusShopping;

  /// No description provided for @listStatusDone.
  ///
  /// In ar, this message translates to:
  /// **'تقضّات'**
  String get listStatusDone;

  /// No description provided for @listEmptyItems.
  ///
  /// In ar, this message translates to:
  /// **'الليستة فارغة، زيد أول حاجة'**
  String get listEmptyItems;

  /// No description provided for @addItem.
  ///
  /// In ar, this message translates to:
  /// **'زيد حاجة'**
  String get addItem;

  /// No description provided for @itemDeleted.
  ///
  /// In ar, this message translates to:
  /// **'{label} تنحّات'**
  String itemDeleted(String label);

  /// No description provided for @itemSheetNew.
  ///
  /// In ar, this message translates to:
  /// **'حاجة جديدة'**
  String get itemSheetNew;

  /// No description provided for @itemSheetEdit.
  ///
  /// In ar, this message translates to:
  /// **'بدّل الحاجة'**
  String get itemSheetEdit;

  /// No description provided for @itemLabel.
  ///
  /// In ar, this message translates to:
  /// **'شنوّة نشريو؟'**
  String get itemLabel;

  /// No description provided for @itemLabelHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلا: طماطم'**
  String get itemLabelHint;

  /// No description provided for @itemBrand.
  ///
  /// In ar, this message translates to:
  /// **'الماركة'**
  String get itemBrand;

  /// No description provided for @itemVariant.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get itemVariant;

  /// No description provided for @itemVariantHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلا: بلا ملح، light'**
  String get itemVariantHint;

  /// No description provided for @itemSize.
  ///
  /// In ar, this message translates to:
  /// **'الحجم'**
  String get itemSize;

  /// No description provided for @itemSizeHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلا: 1.5'**
  String get itemSizeHint;

  /// No description provided for @itemSizeUnit.
  ///
  /// In ar, this message translates to:
  /// **'وحدة الحجم'**
  String get itemSizeUnit;

  /// No description provided for @itemSizeUnitHint.
  ///
  /// In ar, this message translates to:
  /// **'L، g، ml…'**
  String get itemSizeUnitHint;

  /// No description provided for @itemQuantity.
  ///
  /// In ar, this message translates to:
  /// **'قدّاش'**
  String get itemQuantity;

  /// No description provided for @itemUnit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get itemUnit;

  /// No description provided for @itemCategory.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get itemCategory;

  /// No description provided for @itemCriteria.
  ///
  /// In ar, this message translates to:
  /// **'كيفاش تحبّها؟'**
  String get itemCriteria;

  /// No description provided for @itemCriteriaHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلا: طماطم حمراء، موش برشا طايبة'**
  String get itemCriteriaHint;

  /// No description provided for @itemNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get itemNote;

  /// No description provided for @itemMaxPrice.
  ///
  /// In ar, this message translates to:
  /// **'أكثر سوم (بالدينار)'**
  String get itemMaxPrice;

  /// No description provided for @itemSubstitution.
  ///
  /// In ar, this message translates to:
  /// **'كان ما لقاهاش'**
  String get itemSubstitution;

  /// No description provided for @itemPhoto.
  ///
  /// In ar, this message translates to:
  /// **'تصويرة'**
  String get itemPhoto;

  /// No description provided for @itemPhotoAdd.
  ///
  /// In ar, this message translates to:
  /// **'زيد تصويرة'**
  String get itemPhotoAdd;

  /// No description provided for @itemPhotoCamera.
  ///
  /// In ar, this message translates to:
  /// **'صوّر'**
  String get itemPhotoCamera;

  /// No description provided for @itemPhotoGallery.
  ///
  /// In ar, this message translates to:
  /// **'من التصاور'**
  String get itemPhotoGallery;

  /// No description provided for @itemPhotoRemove.
  ///
  /// In ar, this message translates to:
  /// **'نحّي التصويرة'**
  String get itemPhotoRemove;

  /// No description provided for @itemSectionProduct.
  ///
  /// In ar, this message translates to:
  /// **'المنتوج'**
  String get itemSectionProduct;

  /// No description provided for @itemSectionDetails.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get itemSectionDetails;

  /// No description provided for @unitKg.
  ///
  /// In ar, this message translates to:
  /// **'كيلو'**
  String get unitKg;

  /// No description provided for @unitG.
  ///
  /// In ar, this message translates to:
  /// **'غرام'**
  String get unitG;

  /// No description provided for @unitPiece.
  ///
  /// In ar, this message translates to:
  /// **'حبّة'**
  String get unitPiece;

  /// No description provided for @unitL.
  ///
  /// In ar, this message translates to:
  /// **'لتر'**
  String get unitL;

  /// No description provided for @unitPack.
  ///
  /// In ar, this message translates to:
  /// **'باكو'**
  String get unitPack;

  /// No description provided for @substitutionNone.
  ///
  /// In ar, this message translates to:
  /// **'ما تبدّلهاش'**
  String get substitutionNone;

  /// No description provided for @substitutionSameBrand.
  ///
  /// In ar, this message translates to:
  /// **'بدّل بنفس الماركة'**
  String get substitutionSameBrand;

  /// No description provided for @substitutionShopperChoice.
  ///
  /// In ar, this message translates to:
  /// **'على ذوقك'**
  String get substitutionShopperChoice;

  /// No description provided for @uncategorized.
  ///
  /// In ar, this message translates to:
  /// **'بلا قسم'**
  String get uncategorized;

  /// No description provided for @loadError.
  ///
  /// In ar, this message translates to:
  /// **'ما نجمناش نجيبو المعلومات، عاود جرّب'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'عاود'**
  String get retry;

  /// No description provided for @listsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'اعمل أول ليستة وابعثها لشريكك'**
  String get listsEmptyHint;

  /// No description provided for @listEmptyItemsHint.
  ///
  /// In ar, this message translates to:
  /// **'زيد اللي تحتاجو، شريكك يشوفو في نفس الوقت'**
  String get listEmptyItemsHint;

  /// No description provided for @addItemTitle.
  ///
  /// In ar, this message translates to:
  /// **'شنوّة تحب تزيد؟'**
  String get addItemTitle;

  /// No description provided for @quickAddLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الحاجة والكمية'**
  String get quickAddLabel;

  /// No description provided for @quickAddHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: 5 كعبات طماطم'**
  String get quickAddHint;

  /// No description provided for @quickAddButton.
  ///
  /// In ar, this message translates to:
  /// **'زيد'**
  String get quickAddButton;

  /// No description provided for @quickAdded.
  ///
  /// In ar, this message translates to:
  /// **'تزادت: {label}'**
  String quickAdded(String label);

  /// No description provided for @lookupByName.
  ///
  /// In ar, this message translates to:
  /// **'لوّج على المنتوج'**
  String get lookupByName;

  /// No description provided for @addByScan.
  ///
  /// In ar, this message translates to:
  /// **'سكاني الكود-بار'**
  String get addByScan;

  /// No description provided for @addByLink.
  ///
  /// In ar, this message translates to:
  /// **'حط لينك متاع منتوج'**
  String get addByLink;

  /// No description provided for @addByPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صوّر المنتوج'**
  String get addByPhoto;

  /// No description provided for @addByForm.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الفيشة كاملة'**
  String get addByForm;

  /// No description provided for @linkDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'لينك المنتوج'**
  String get linkDialogTitle;

  /// No description provided for @linkHint.
  ///
  /// In ar, this message translates to:
  /// **'https://…'**
  String get linkHint;

  /// No description provided for @linkInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اللينك موش صحيح'**
  String get linkInvalid;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'لوّج'**
  String get search;

  /// No description provided for @proposalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار المنتوج'**
  String get proposalsTitle;

  /// No description provided for @proposalsLoading.
  ///
  /// In ar, this message translates to:
  /// **'قاعدين نلوّجو…'**
  String get proposalsLoading;

  /// No description provided for @proposalPick.
  ///
  /// In ar, this message translates to:
  /// **'هذا هو'**
  String get proposalPick;

  /// No description provided for @proposalsMore.
  ///
  /// In ar, this message translates to:
  /// **'ورّيني أخرين'**
  String get proposalsMore;

  /// No description provided for @proposalsNone.
  ///
  /// In ar, this message translates to:
  /// **'ما لقينا حتى منتوج'**
  String get proposalsNone;

  /// No description provided for @proposalsManual.
  ///
  /// In ar, this message translates to:
  /// **'نكتبو بيدي'**
  String get proposalsManual;

  /// No description provided for @lookupNotFoundBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الكود هذا موش معروف، كمّل الفيشة بيدك'**
  String get lookupNotFoundBarcode;

  /// No description provided for @lookupBadLink.
  ///
  /// In ar, this message translates to:
  /// **'اللينك هذا ما نجمناش نقراوه'**
  String get lookupBadLink;

  /// No description provided for @lookupUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'اللوج موش متوفّر توّا، كمّل بيدك'**
  String get lookupUnavailable;

  /// No description provided for @lookupError.
  ///
  /// In ar, this message translates to:
  /// **'صار مشكل، عاود جرّب'**
  String get lookupError;

  /// No description provided for @scanBarcodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا على الكود-بار'**
  String get scanBarcodeTitle;

  /// No description provided for @unitToConfirm.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت فالوحدة'**
  String get unitToConfirm;

  /// No description provided for @productSourceOff.
  ///
  /// In ar, this message translates to:
  /// **'من Open Food Facts'**
  String get productSourceOff;

  /// No description provided for @productSourceWeb.
  ///
  /// In ar, this message translates to:
  /// **'من الويب'**
  String get productSourceWeb;

  /// No description provided for @productSourcePhoto.
  ///
  /// In ar, this message translates to:
  /// **'من التصويرة'**
  String get productSourcePhoto;

  /// No description provided for @productSourceManual.
  ///
  /// In ar, this message translates to:
  /// **'مكتوب باليد'**
  String get productSourceManual;

  /// No description provided for @addByVoice.
  ///
  /// In ar, this message translates to:
  /// **'قول بصوتك'**
  String get addByVoice;

  /// No description provided for @voiceTitle.
  ///
  /// In ar, this message translates to:
  /// **'قول بصوتك'**
  String get voiceTitle;

  /// No description provided for @voiceIntro.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الميكرو وقول شنوّة تحب تشري'**
  String get voiceIntro;

  /// No description provided for @voiceExample.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: نحبك تشري لي 5 كيلو طماطم و كيلو دجاج'**
  String get voiceExample;

  /// No description provided for @voiceStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدا التسجيل'**
  String get voiceStart;

  /// No description provided for @voiceStop.
  ///
  /// In ar, this message translates to:
  /// **'وفّا'**
  String get voiceStop;

  /// No description provided for @voiceListening.
  ///
  /// In ar, this message translates to:
  /// **'نسمع فيك…'**
  String get voiceListening;

  /// No description provided for @voiceSeconds.
  ///
  /// In ar, this message translates to:
  /// **'{seconds} ثانية'**
  String voiceSeconds(int seconds);

  /// No description provided for @voiceProcessing.
  ///
  /// In ar, this message translates to:
  /// **'قاعدين نفهمو…'**
  String get voiceProcessing;

  /// No description provided for @voiceHeard.
  ///
  /// In ar, this message translates to:
  /// **'سمعنا'**
  String get voiceHeard;

  /// No description provided for @voiceAddAll.
  ///
  /// In ar, this message translates to:
  /// **'زيد الكل'**
  String get voiceAddAll;

  /// No description provided for @voiceRetry.
  ///
  /// In ar, this message translates to:
  /// **'عاود سجّل'**
  String get voiceRetry;

  /// No description provided for @voiceRemoveItem.
  ///
  /// In ar, this message translates to:
  /// **'نحّي'**
  String get voiceRemoveItem;

  /// No description provided for @voiceNoItems.
  ///
  /// In ar, this message translates to:
  /// **'ما فهمناش حتى حاجة، عاود قول'**
  String get voiceNoItems;

  /// No description provided for @voiceNothingHeard.
  ///
  /// In ar, this message translates to:
  /// **'ما سمعنا شي، قرّب التليفون وعاود'**
  String get voiceNothingHeard;

  /// No description provided for @voiceUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الصوت موش متوفّر توّا'**
  String get voiceUnavailable;

  /// No description provided for @voiceError.
  ///
  /// In ar, this message translates to:
  /// **'صار مشكل، عاود جرّب'**
  String get voiceError;

  /// No description provided for @voiceMicDenied.
  ///
  /// In ar, this message translates to:
  /// **'لازم تعطي الإذن للميكرو باش نسمعوك'**
  String get voiceMicDenied;

  /// No description provided for @voiceAdded.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تزادت حاجة} other{تزادو {count} حوايج}}'**
  String voiceAdded(int count);

  /// No description provided for @voiceEngineUsed.
  ///
  /// In ar, this message translates to:
  /// **'فهمناك بـ {engine}'**
  String voiceEngineUsed(String engine);

  /// No description provided for @settingsVoiceEngine.
  ///
  /// In ar, this message translates to:
  /// **'محرّك الصوت'**
  String get settingsVoiceEngine;

  /// No description provided for @settingsVoiceEngineHint.
  ///
  /// In ar, this message translates to:
  /// **'جرّب الزوز واختار اللي يفهمك خير'**
  String get settingsVoiceEngineHint;

  /// No description provided for @engineGoogle.
  ///
  /// In ar, this message translates to:
  /// **'Google'**
  String get engineGoogle;

  /// No description provided for @engineOpenai.
  ///
  /// In ar, this message translates to:
  /// **'OpenAI'**
  String get engineOpenai;

  /// No description provided for @shoppingTitle.
  ///
  /// In ar, this message translates to:
  /// **'مود القضية'**
  String get shoppingTitle;

  /// No description provided for @shoppingStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدا القضية'**
  String get shoppingStart;

  /// No description provided for @shoppingOpen.
  ///
  /// In ar, this message translates to:
  /// **'ارجع للقضية'**
  String get shoppingOpen;

  /// No description provided for @shoppingRecap.
  ///
  /// In ar, this message translates to:
  /// **'شوف الملخّص'**
  String get shoppingRecap;

  /// No description provided for @shoppingRemaining.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{كمّلت الكل} other{باقي {count}}}'**
  String shoppingRemaining(int count);

  /// No description provided for @shoppingScan.
  ///
  /// In ar, this message translates to:
  /// **'سكاني'**
  String get shoppingScan;

  /// No description provided for @shoppingFinish.
  ///
  /// In ar, this message translates to:
  /// **'كمّلت القضية'**
  String get shoppingFinish;

  /// No description provided for @shoppingFinishConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'كمّلت؟'**
  String get shoppingFinishConfirmTitle;

  /// No description provided for @shoppingFinishConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{باقية حاجة وحدة ما تعلّمتش.} other{باقيين {count} حوايج ما تعلّموش.}} يتحسبو اللي ما تلقاوش.'**
  String shoppingFinishConfirmBody(int count);

  /// No description provided for @shoppingFinishConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إيه، كمّلت'**
  String get shoppingFinishConfirm;

  /// No description provided for @shoppingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الليستة فارغة، ما فماش شنوّة تشري'**
  String get shoppingEmpty;

  /// No description provided for @itemFound.
  ///
  /// In ar, this message translates to:
  /// **'لقيتها'**
  String get itemFound;

  /// No description provided for @itemMissing.
  ///
  /// In ar, this message translates to:
  /// **'ما لقيتهاش'**
  String get itemMissing;

  /// No description provided for @itemBackToPending.
  ///
  /// In ar, this message translates to:
  /// **'رجّعها للّيستة'**
  String get itemBackToPending;

  /// No description provided for @itemCheckByScan.
  ///
  /// In ar, this message translates to:
  /// **'سكاني باش نتأكّد'**
  String get itemCheckByScan;

  /// No description provided for @itemStatusMissing.
  ///
  /// In ar, this message translates to:
  /// **'ما تلقاتش'**
  String get itemStatusMissing;

  /// No description provided for @itemStatusFound.
  ///
  /// In ar, this message translates to:
  /// **'في القفّة'**
  String get itemStatusFound;

  /// No description provided for @verdictLookingUp.
  ///
  /// In ar, this message translates to:
  /// **'نثبّتو في المنتوج…'**
  String get verdictLookingUp;

  /// No description provided for @verdictMatchTitle.
  ///
  /// In ar, this message translates to:
  /// **'هي هي!'**
  String get verdictMatchTitle;

  /// No description provided for @verdictMatchBody.
  ///
  /// In ar, this message translates to:
  /// **'نفس المنتوج اللي في الليستة'**
  String get verdictMatchBody;

  /// No description provided for @verdictMatchAction.
  ///
  /// In ar, this message translates to:
  /// **'حطّها في القفّة'**
  String get verdictMatchAction;

  /// No description provided for @verdictCloseTitle.
  ///
  /// In ar, this message translates to:
  /// **'قريبة، أما موش بالضبط'**
  String get verdictCloseTitle;

  /// No description provided for @verdictCloseBody.
  ///
  /// In ar, this message translates to:
  /// **'نفس الماركة، أما الحجم ولا النوع موش كيف كيف'**
  String get verdictCloseBody;

  /// No description provided for @verdictDifferentTitle.
  ///
  /// In ar, this message translates to:
  /// **'منتوج آخر'**
  String get verdictDifferentTitle;

  /// No description provided for @verdictDifferentBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا موش اللي في الليستة'**
  String get verdictDifferentBody;

  /// No description provided for @verdictNotInList.
  ///
  /// In ar, this message translates to:
  /// **'ما لقيناهوش في الليستة'**
  String get verdictNotInList;

  /// No description provided for @verdictExpected.
  ///
  /// In ar, this message translates to:
  /// **'في الليستة: {label}'**
  String verdictExpected(String label);

  /// No description provided for @verdictScanned.
  ///
  /// In ar, this message translates to:
  /// **'اللي في يدّك: {product}'**
  String verdictScanned(String product);

  /// No description provided for @verdictUnknownProduct.
  ///
  /// In ar, this message translates to:
  /// **'منتوج موش معروف'**
  String get verdictUnknownProduct;

  /// No description provided for @verdictRescan.
  ///
  /// In ar, this message translates to:
  /// **'عاود سكاني'**
  String get verdictRescan;

  /// No description provided for @verdictBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get verdictBack;

  /// No description provided for @recapTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخّص القضية'**
  String get recapTitle;

  /// No description provided for @recapThanks.
  ///
  /// In ar, this message translates to:
  /// **'يعطيك الصحة!'**
  String get recapThanks;

  /// No description provided for @recapFound.
  ///
  /// In ar, this message translates to:
  /// **'تشرات'**
  String get recapFound;

  /// No description provided for @recapSubstituted.
  ///
  /// In ar, this message translates to:
  /// **'تبدّلت'**
  String get recapSubstituted;

  /// No description provided for @recapMissing.
  ///
  /// In ar, this message translates to:
  /// **'ما تلقاتش'**
  String get recapMissing;

  /// No description provided for @recapPending.
  ///
  /// In ar, this message translates to:
  /// **'تستنّى في الجواب'**
  String get recapPending;

  /// No description provided for @recapBackToLists.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للّيستات'**
  String get recapBackToLists;

  /// No description provided for @sendList.
  ///
  /// In ar, this message translates to:
  /// **'ابعث الليستة'**
  String get sendList;

  /// No description provided for @listSentSnack.
  ///
  /// In ar, this message translates to:
  /// **'الليستة تبعثت'**
  String get listSentSnack;

  /// No description provided for @verdictPropose.
  ///
  /// In ar, this message translates to:
  /// **'ابعثها كبديل'**
  String get verdictPropose;

  /// No description provided for @substitutionSent.
  ///
  /// In ar, this message translates to:
  /// **'بعثنا البديل، نستنّاو الجواب'**
  String get substitutionSent;

  /// No description provided for @substitutionWaiting.
  ///
  /// In ar, this message translates to:
  /// **'تستنّى في الجواب'**
  String get substitutionWaiting;

  /// No description provided for @detailPropose.
  ///
  /// In ar, this message translates to:
  /// **'اقترح بديل'**
  String get detailPropose;

  /// No description provided for @proposeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اقترح بديل'**
  String get proposeTitle;

  /// No description provided for @proposeHint.
  ///
  /// In ar, this message translates to:
  /// **'شنوّة لقيت في عوض {item}؟'**
  String proposeHint(String item);

  /// No description provided for @proposeLabel.
  ///
  /// In ar, this message translates to:
  /// **'البديل'**
  String get proposeLabel;

  /// No description provided for @proposeAddPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صوّرو'**
  String get proposeAddPhoto;

  /// No description provided for @proposeChangePhoto.
  ///
  /// In ar, this message translates to:
  /// **'بدّل التصويرة'**
  String get proposeChangePhoto;

  /// No description provided for @proposeSend.
  ///
  /// In ar, this message translates to:
  /// **'ابعث'**
  String get proposeSend;

  /// No description provided for @substitutionTitle.
  ///
  /// In ar, this message translates to:
  /// **'بديل'**
  String get substitutionTitle;

  /// No description provided for @substitutionAsked.
  ///
  /// In ar, this message translates to:
  /// **'اللي في الليستة'**
  String get substitutionAsked;

  /// No description provided for @substitutionProposed.
  ///
  /// In ar, this message translates to:
  /// **'البديل اللي جابو'**
  String get substitutionProposed;

  /// No description provided for @substitutionAccept.
  ///
  /// In ar, this message translates to:
  /// **'إيه، خوذها'**
  String get substitutionAccept;

  /// No description provided for @substitutionRefuse.
  ///
  /// In ar, this message translates to:
  /// **'لا، خلّيها'**
  String get substitutionRefuse;

  /// No description provided for @substitutionTimeLeft.
  ///
  /// In ar, this message translates to:
  /// **'{minutes, plural, =0{أقل من دقيقة باش تجاوب} =1{باقي دقيقة باش تجاوب} =2{باقي دقيقتين باش تجاوب} few{باقي {minutes} دقايق باش تجاوب} other{باقي {minutes} دقيقة باش تجاوب}}'**
  String substitutionTimeLeft(int minutes);

  /// No description provided for @substitutionRuleHint.
  ///
  /// In ar, this message translates to:
  /// **'كان ما جاوبتش: {rule}'**
  String substitutionRuleHint(String rule);

  /// No description provided for @substitutionAccepted.
  ///
  /// In ar, this message translates to:
  /// **'البديل تقبل'**
  String get substitutionAccepted;

  /// No description provided for @substitutionRefused.
  ///
  /// In ar, this message translates to:
  /// **'البديل ما تقبلش'**
  String get substitutionRefused;

  /// No description provided for @substitutionAutoApplied.
  ///
  /// In ar, this message translates to:
  /// **'الوقت فات، البديل تقبل حسب القاعدة'**
  String get substitutionAutoApplied;

  /// No description provided for @substitutionAlreadyDecided.
  ///
  /// In ar, this message translates to:
  /// **'البديل هذا تجاوب عليه قبل'**
  String get substitutionAlreadyDecided;

  /// No description provided for @substitutionPendingPill.
  ///
  /// In ar, this message translates to:
  /// **'بديل يستنّى فيك'**
  String get substitutionPendingPill;

  /// No description provided for @settingsNotifications.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In ar, this message translates to:
  /// **'ليستة تبعثت، قضية بدات، بديل، قضية كملت'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsNotificationsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات مازالت موش مربوطة في النسخة هاذي'**
  String get settingsNotificationsUnavailable;

  /// No description provided for @notificationsDenied.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات مسكّرة في التليفون، تنجم تحلّها من الإعدادات'**
  String get notificationsDenied;

  /// No description provided for @settingsSubstitutionDelay.
  ///
  /// In ar, this message translates to:
  /// **'وقت الجواب على البديل'**
  String get settingsSubstitutionDelay;

  /// No description provided for @settingsSubstitutionDelayHint.
  ///
  /// In ar, this message translates to:
  /// **'كان ما جاوبتش في الوقت، تتطبّق القاعدة اللي اخترتها للحاجة'**
  String get settingsSubstitutionDelayHint;

  /// No description provided for @delayOption.
  ///
  /// In ar, this message translates to:
  /// **'{minutes, plural, =2{دقيقتين} few{{minutes} دقايق} other{{minutes} دقيقة}}'**
  String delayOption(int minutes);

  /// No description provided for @pushOpen.
  ///
  /// In ar, this message translates to:
  /// **'شوف'**
  String get pushOpen;

  /// No description provided for @pushListSentTitle.
  ///
  /// In ar, this message translates to:
  /// **'ليستة جديدة'**
  String get pushListSentTitle;

  /// Notification envoyée par le serveur (Edge Function notify).
  ///
  /// In ar, this message translates to:
  /// **'{title} — من عند {name}'**
  String pushListSentBody(String title, String name);

  /// No description provided for @pushShoppingStartedTitle.
  ///
  /// In ar, this message translates to:
  /// **'القضية بدات'**
  String get pushShoppingStartedTitle;

  /// No description provided for @pushShoppingStartedBody.
  ///
  /// In ar, this message translates to:
  /// **'{name} في الحانوت توّا: {title}'**
  String pushShoppingStartedBody(String title, String name);

  /// No description provided for @pushSubstitutionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحب بديل؟'**
  String get pushSubstitutionTitle;

  /// No description provided for @pushSubstitutionBody.
  ///
  /// In ar, this message translates to:
  /// **'ما فماش {item}. نجيبو {proposal}؟'**
  String pushSubstitutionBody(String item, String proposal);

  /// No description provided for @pushShoppingDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'القضية كملت'**
  String get pushShoppingDoneTitle;

  /// No description provided for @pushShoppingDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'{title} — يعطيكم الصحة! شوف الملخّص'**
  String pushShoppingDoneBody(String title);

  /// No description provided for @pushSomeone.
  ///
  /// In ar, this message translates to:
  /// **'حد من الدار'**
  String get pushSomeone;

  /// No description provided for @genericError.
  ///
  /// In ar, this message translates to:
  /// **'صار مشكل، عاود جرّب'**
  String get genericError;

  /// No description provided for @offlineBanner.
  ///
  /// In ar, this message translates to:
  /// **'ما فماش إنترنت، نبعثو كي ترجع'**
  String get offlineBanner;

  /// No description provided for @offlinePending.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{حاجة وحدة مازالت ما تبعثتش} =2{زوز حاجات مازالو ما تبعثوش} few{{count} حاجات مازالو ما تبعثوش} other{{count} حاجة مازالو ما تبعثوش}}'**
  String offlinePending(int count);

  /// No description provided for @offlineUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'هاذي يلزمها إنترنت، جرّبها كي ترجع الكونكسيون'**
  String get offlineUnavailable;

  /// No description provided for @addFromFavorites.
  ///
  /// In ar, this message translates to:
  /// **'اللي نشريو ديما'**
  String get addFromFavorites;

  /// No description provided for @favoritesTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللي نشريو ديما'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مازال ما شرينا حتى شي'**
  String get favoritesEmpty;

  /// No description provided for @favoritesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'كي تكمّل قضية، الحاجات اللي تشرات يظهرو هوني'**
  String get favoritesEmptyHint;

  /// No description provided for @favoriteAdded.
  ///
  /// In ar, this message translates to:
  /// **'{label} تزادت'**
  String favoriteAdded(String label);

  /// No description provided for @favoriteInList.
  ///
  /// In ar, this message translates to:
  /// **'موجودة في الليستة'**
  String get favoriteInList;

  /// No description provided for @favoriteRemoved.
  ///
  /// In ar, this message translates to:
  /// **'{label} تنحّات من هوني'**
  String favoriteRemoved(String label);

  /// No description provided for @favoriteTimes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تشرات مرّة} =2{تشرات مرّتين} few{تشرات {count} مرّات} other{تشرات {count} مرّة}}'**
  String favoriteTimes(int count);

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'رجّع'**
  String get undo;

  /// No description provided for @displayNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'إسمك'**
  String get displayNameLabel;

  /// No description provided for @displayNameHint.
  ///
  /// In ar, this message translates to:
  /// **'باش يعرفو في الدار شكون بعث'**
  String get displayNameHint;

  /// No description provided for @displayNameEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما عطيتش إسمك'**
  String get displayNameEmpty;

  /// No description provided for @householdSection.
  ///
  /// In ar, this message translates to:
  /// **'الدار'**
  String get householdSection;

  /// No description provided for @householdMembers.
  ///
  /// In ar, this message translates to:
  /// **'اللي في الدار'**
  String get householdMembers;

  /// No description provided for @memberYou.
  ///
  /// In ar, this message translates to:
  /// **'{name} (إنت)'**
  String memberYou(String name);

  /// No description provided for @memberUnnamed.
  ///
  /// In ar, this message translates to:
  /// **'بلا إسم'**
  String get memberUnnamed;

  /// No description provided for @dataSection.
  ///
  /// In ar, this message translates to:
  /// **'المعطيات متاعك'**
  String get dataSection;

  /// No description provided for @exportData.
  ///
  /// In ar, this message translates to:
  /// **'خوذ نسخة من المعطيات متاعك'**
  String get exportData;

  /// No description provided for @exportDataHint.
  ///
  /// In ar, this message translates to:
  /// **'ملف فيه الليستات والحاجات الكل'**
  String get exportDataHint;

  /// No description provided for @exportSubject.
  ///
  /// In ar, this message translates to:
  /// **'المعطيات متاعي في القضية'**
  String get exportSubject;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'فسّخ الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHint.
  ///
  /// In ar, this message translates to:
  /// **'الحساب والإسم متاعك يتفسخو'**
  String get deleteAccountHint;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'متأكّد؟'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBodyShared.
  ///
  /// In ar, this message translates to:
  /// **'الحساب متاعك يتفسخ. الدار والليستات يقعدو للّي معاك.'**
  String get deleteConfirmBodyShared;

  /// No description provided for @deleteConfirmBodyAlone.
  ///
  /// In ar, this message translates to:
  /// **'إنت وحدك في الدار: الحساب، الدار، الليستات والتصاور الكل يتفسخو.'**
  String get deleteConfirmBodyAlone;

  /// No description provided for @continueLabel.
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get continueLabel;

  /// No description provided for @deleteFinalTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر سؤال'**
  String get deleteFinalTitle;

  /// No description provided for @deleteFinalBody.
  ///
  /// In ar, this message translates to:
  /// **'ما تنجمش ترجّعو بعد. نفسخو الحساب توّا؟'**
  String get deleteFinalBody;

  /// No description provided for @deleteFinalConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إيه، فسّخ'**
  String get deleteFinalConfirm;

  /// No description provided for @appSection.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق'**
  String get appSection;

  /// No description provided for @verdictTakeAnyway.
  ///
  /// In ar, this message translates to:
  /// **'نخوذها هكا'**
  String get verdictTakeAnyway;

  /// No description provided for @shoppingAllDone.
  ///
  /// In ar, this message translates to:
  /// **'لقيت كل شي، يعطيك الصحة!'**
  String get shoppingAllDone;

  /// No description provided for @shoppingFinishShort.
  ///
  /// In ar, this message translates to:
  /// **'كمّلت'**
  String get shoppingFinishShort;

  /// No description provided for @itemInBasket.
  ///
  /// In ar, this message translates to:
  /// **'في القفّة'**
  String get itemInBasket;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordNeedEmail.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الإيميل متاعك الفوق، ونبعثولك رابط'**
  String get forgotPasswordNeedEmail;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In ar, this message translates to:
  /// **'بعثنالك إيميل فيه رابط باش تختار كلمة سر جديدة'**
  String get forgotPasswordSent;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'ورّي كلمة السر'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'خبّي كلمة السر'**
  String get hidePassword;

  /// No description provided for @newPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر جديدة'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordBody.
  ///
  /// In ar, this message translates to:
  /// **'اختار كلمة سر جديدة للحساب متاعك.'**
  String get newPasswordBody;

  /// No description provided for @newPasswordSave.
  ///
  /// In ar, this message translates to:
  /// **'سجّل كلمة السر'**
  String get newPasswordSave;

  /// No description provided for @newPasswordSaved.
  ///
  /// In ar, this message translates to:
  /// **'تبدّلت كلمة السر'**
  String get newPasswordSaved;

  /// No description provided for @startShoppingConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبدا القضية توّا؟'**
  String get startShoppingConfirmTitle;

  /// No description provided for @startShoppingConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'شريكك باش يوصلو تنبيه إلّي القضية بدات.'**
  String get startShoppingConfirmBody;

  /// No description provided for @startShoppingConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إيه، نبدا'**
  String get startShoppingConfirm;

  /// No description provided for @listRename.
  ///
  /// In ar, this message translates to:
  /// **'بدّل الإسم'**
  String get listRename;

  /// No description provided for @listDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف الليستة'**
  String get listDelete;

  /// No description provided for @listDeleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحذف «{title}»؟'**
  String listDeleteConfirmTitle(String title);

  /// No description provided for @listDeleteConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'الليستة والحوايج اللي فيها يتنحّاو عندكم الزوز.'**
  String get listDeleteConfirmBody;

  /// No description provided for @listDeleted.
  ///
  /// In ar, this message translates to:
  /// **'الليستة تنحّات'**
  String get listDeleted;

  /// No description provided for @listMenu.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الليستة'**
  String get listMenu;

  /// No description provided for @itemDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف الحاجة'**
  String get itemDelete;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من الحساب؟'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'تنجم ترجع وقتلّي تحب بنفس الإيميل.'**
  String get signOutConfirmBody;

  /// No description provided for @signOutPendingBody.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فمّا حاجة وحدة مازالت ما تبعثتش} other{فمّا {count} حوايج مازالو ما تبعثوش}}. كان تخرج توّا يضيعو، استنّى حتى يرجع الإنترنت.'**
  String signOutPendingBody(int count);

  /// No description provided for @signOutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إيه، نخرج'**
  String get signOutConfirm;

  /// No description provided for @unsavedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحب تسجّل؟'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In ar, this message translates to:
  /// **'بدّلت حوايج في الفيشة وما سجّلتهمش.'**
  String get unsavedBody;

  /// No description provided for @unsavedDiscard.
  ///
  /// In ar, this message translates to:
  /// **'ما تسجّلش'**
  String get unsavedDiscard;

  /// No description provided for @soundsSetting.
  ///
  /// In ar, this message translates to:
  /// **'الصوت والرعشة'**
  String get soundsSetting;

  /// No description provided for @soundsSettingHint.
  ///
  /// In ar, this message translates to:
  /// **'كي تسكاني حاجة في الحانوت'**
  String get soundsSettingHint;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'داركم واجدة! 🎉'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'قلّنا إسمك واستدعي شريكك باش تقضيو مع بعضكم.'**
  String get welcomeBody;

  /// No description provided for @welcomeNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'شنوّة إسمك؟'**
  String get welcomeNameLabel;

  /// No description provided for @welcomeInvite.
  ///
  /// In ar, this message translates to:
  /// **'استدعي شريكك'**
  String get welcomeInvite;

  /// No description provided for @welcomeLater.
  ///
  /// In ar, this message translates to:
  /// **'من بعد'**
  String get welcomeLater;

  /// No description provided for @inviteShort.
  ///
  /// In ar, this message translates to:
  /// **'استدعي'**
  String get inviteShort;

  /// No description provided for @saveItemError.
  ///
  /// In ar, this message translates to:
  /// **'ما نجمناش نسجّلو الحاجة، عاود جرّب'**
  String get saveItemError;

  /// No description provided for @createListError.
  ///
  /// In ar, this message translates to:
  /// **'ما نجمناش نعملو الليستة، عاود جرّب'**
  String get createListError;

  /// No description provided for @quantityLess.
  ///
  /// In ar, this message translates to:
  /// **'نقّص'**
  String get quantityLess;

  /// No description provided for @quantityMore.
  ///
  /// In ar, this message translates to:
  /// **'زيد'**
  String get quantityMore;

  /// No description provided for @itemMoreDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل أخرى (الماركة، الحجم، السوم)'**
  String get itemMoreDetails;

  /// No description provided for @languageSetting.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageSetting;

  /// No description provided for @languageSystem.
  ///
  /// In ar, this message translates to:
  /// **'لغة التليفون'**
  String get languageSystem;

  /// Nom de la langue dans sa propre langue : identique dans tous les fichiers.
  ///
  /// In ar, this message translates to:
  /// **'تونسي'**
  String get languageTunisian;

  /// No description provided for @languageFrench.
  ///
  /// In ar, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Séparateur entre éléments d'une énumération.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// Noms des rayons par slug ; la base garde name_ar, ces textes servent à traduire.
  ///
  /// In ar, this message translates to:
  /// **'غلة'**
  String get categoryFruits;

  /// No description provided for @categoryLegumes.
  ///
  /// In ar, this message translates to:
  /// **'خضرة'**
  String get categoryLegumes;

  /// No description provided for @categoryBoucherie.
  ///
  /// In ar, this message translates to:
  /// **'جزار'**
  String get categoryBoucherie;

  /// No description provided for @categoryPoissonnerie.
  ///
  /// In ar, this message translates to:
  /// **'حوت'**
  String get categoryPoissonnerie;

  /// No description provided for @categoryCremerie.
  ///
  /// In ar, this message translates to:
  /// **'حليب و مشتقاتو'**
  String get categoryCremerie;

  /// No description provided for @categoryBoulangerie.
  ///
  /// In ar, this message translates to:
  /// **'خبز و مرطبات'**
  String get categoryBoulangerie;

  /// No description provided for @categoryEpicerie.
  ///
  /// In ar, this message translates to:
  /// **'عطرية'**
  String get categoryEpicerie;

  /// No description provided for @categoryBoissons.
  ///
  /// In ar, this message translates to:
  /// **'مشروبات'**
  String get categoryBoissons;

  /// No description provided for @categorySurgeles.
  ///
  /// In ar, this message translates to:
  /// **'مجمّد'**
  String get categorySurgeles;

  /// No description provided for @categoryHygiene.
  ///
  /// In ar, this message translates to:
  /// **'نظافة و تنظيف'**
  String get categoryHygiene;

  /// No description provided for @categoryBebe.
  ///
  /// In ar, this message translates to:
  /// **'صغار'**
  String get categoryBebe;

  /// No description provided for @categoryOther.
  ///
  /// In ar, this message translates to:
  /// **'حاجات أخرى'**
  String get categoryOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
