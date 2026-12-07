/// Configuration injectée au build avec `--dart-define`.
///
/// Seules des valeurs publiques vont ici : l'URL du projet Supabase et sa clé
/// publique (publishable / anon) (protégée par la Row Level Security). Les clés secrètes restent
/// dans les Edge Functions.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Schéma de lien profond utilisé pour le retour de connexion Apple/Google.
  static const authRedirectUrl = 'tn.alqadhiya.app://login-callback';

  /// Firebase Cloud Messaging (valeurs publiques des fichiers google-services.json
  /// et GoogleService-Info.plist), passées avec `--dart-define-from-file`.
  static const firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const firebaseSenderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const firebaseAndroidApiKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const firebaseAndroidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const firebaseIosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const firebaseIosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');

  static bool get isFirebaseConfigured =>
      firebaseProjectId.isNotEmpty && firebaseSenderId.isNotEmpty;

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
