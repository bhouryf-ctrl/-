import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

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

  /// No description provided for @householdPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'هنا تعمل داركم ولّا تدخل لدار عندك فيها دعوة، بالرابط ولّا بالـ QR'**
  String get householdPlaceholder;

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
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
