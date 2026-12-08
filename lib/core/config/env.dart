import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuration injectée au build avec `--dart-define`.
///
/// Seules des valeurs publiques vont ici : l'URL du projet Supabase et sa clé
/// publique (publishable / anon) (protégée par la Row Level Security). Les clés secrètes restent
/// dans les Edge Functions.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Schéma de lien profond utilisé pour le retour de connexion Apple/Google.
  /// Connexion Apple : à activer (--dart-define=APPLE_SIGN_IN=true) une fois configurée dans Supabase.
  static const appleSignInEnabled = bool.fromEnvironment('APPLE_SIGN_IN');

  static const _appRedirectUrl = 'tn.alqadhiya.app://login-callback';

  /// Sur le web, le lien de l'e-mail ramène à la page de l'application elle-même.
  static String get authRedirectUrl => kIsWeb ? '${Uri.base.origin}${Uri.base.path}' : _appRedirectUrl;

  /// Firebase Cloud Messaging (valeurs publiques des fichiers google-services.json
  /// et GoogleService-Info.plist), passées avec `--dart-define-from-file`.
  static const firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const firebaseSenderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const firebaseAndroidApiKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const firebaseAndroidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const firebaseIosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const firebaseIosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');

  static bool get isFirebaseConfigured => firebaseProjectId.isNotEmpty && firebaseSenderId.isNotEmpty;

  static bool get isSupabaseConfigured => supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
