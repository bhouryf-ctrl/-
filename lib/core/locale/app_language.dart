import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Langues de l'application, choisies dans les réglages et gardées sur le téléphone.
enum AppLanguage {
  tunisian(Locale('ar', 'TN'), 'تونسي'),
  french(Locale('fr'), 'Français'),
  english(Locale('en'), 'English');

  const AppLanguage(this.locale, this.nativeName);
  final Locale locale;

  /// Nom affiché dans le choix de langue, toujours écrit dans sa propre langue.
  final String nativeName;

  /// Code envoyé au serveur (dictée vocale) : ar, fr ou en.
  String get code => locale.languageCode;

  static AppLanguage fromName(String? name) =>
      AppLanguage.values.where((l) => l.name == name).firstOrNull ?? AppLanguage.tunisian;
}

const appLanguageKey = 'app_language';

/// Langue lue au démarrage (main.dart), avant le premier écran : pas de changement de langue visible.
final initialAppLanguageProvider = Provider<AppLanguage>((ref) => AppLanguage.tunisian);

/// Lit la langue enregistrée ; tunisien si rien n'est enregistré ou si le stockage est indisponible.
Future<AppLanguage> loadAppLanguage() async {
  try {
    return AppLanguage.fromName((await SharedPreferences.getInstance()).getString(appLanguageKey));
  } catch (_) {
    return AppLanguage.tunisian;
  }
}

class AppLanguageSetting extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.watch(initialAppLanguageProvider);

  Future<void> set(AppLanguage language) async {
    state = language;
    try {
      await (await SharedPreferences.getInstance()).setString(appLanguageKey, language.name);
    } catch (_) {
      // Stockage indisponible : la langue vaut pour cette session.
    }
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageSetting, AppLanguage>(AppLanguageSetting.new);
