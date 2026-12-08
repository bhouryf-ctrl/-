import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Langues proposées. Le tunisien reste la langue de référence.
enum AppLanguage {
  tunisian(Locale('ar', 'TN')),
  french(Locale('fr')),
  english(Locale('en'));

  const AppLanguage(this.locale);
  final Locale locale;

  static List<Locale> get locales => [for (final l in values) l.locale];

  /// Langue du téléphone si elle est proposée, sinon le tunisien.
  static Locale resolve(Locale? device) => switch (device?.languageCode) {
    'fr' => french.locale,
    'en' => english.locale,
    _ => tunisian.locale,
  };
}

/// Choix de langue gardé sur l'appareil ; null : suivre la langue du téléphone.
class AppLanguageChoice extends Notifier<AppLanguage?> {
  AppLanguageChoice({this.initial, this.persist = true});

  /// Valeur de départ imposée (tests) : aucune lecture des préférences.
  final AppLanguage? initial;
  final bool persist;

  static const _key = 'app_language';

  @override
  AppLanguage? build() {
    if (initial == null && persist) _load();
    return initial;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(_key);
      final match = AppLanguage.values.where((l) => l.name == saved);
      if (match.isNotEmpty) state = match.first;
    } catch (_) {}
  }

  Future<void> set(AppLanguage? language) async {
    state = language;
    if (!persist) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (language == null) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, language.name);
      }
    } catch (_) {}
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageChoice, AppLanguage?>(AppLanguageChoice.new);
