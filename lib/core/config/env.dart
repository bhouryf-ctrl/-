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

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
