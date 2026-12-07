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
  String get householdPlaceholder =>
      'هنا تعمل داركم ولّا تدخل لدار عندك فيها دعوة، بالرابط ولّا بالـ QR';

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
}
