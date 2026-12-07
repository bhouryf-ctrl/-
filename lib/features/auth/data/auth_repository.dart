import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';

/// Utilisateur connecté, réduit à ce dont l'interface a besoin.
class AppUser {
  const AppUser({required this.id, this.email});
  final String id;
  final String? email;
}

enum SignUpResult { signedIn, needsEmailConfirmation }

/// Erreur d'authentification typée, traduite par l'interface.
class AuthFailure implements Exception {
  const AuthFailure(this.kind);
  final AuthFailureKind kind;
}

enum AuthFailureKind { invalidCredentials, notConfigured, unknown }

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<void> signInWithEmail(String email, String password);
  Future<SignUpResult> signUpWithEmail(String email, String password);
  Future<void> signInWithApple();
  Future<void> signInWithGoogle();
  Future<void> signOut();

  /// Envoie un lien pour choisir un nouveau mot de passe.
  Future<void> sendPasswordReset(String email);

  /// Émet quand l'utilisateur revient par le lien « mot de passe oublié ».
  Stream<void> passwordRecovery();

  /// Enregistre le nouveau mot de passe de l'utilisateur connecté.
  Future<void> updatePassword(String password);
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;

  AppUser? _map(User? u) => u == null ? null : AppUser(id: u.id, email: u.email);

  @override
  Stream<AppUser?> authStateChanges() => _client.auth.onAuthStateChange.map((s) => _map(s.session?.user));

  @override
  AppUser? get currentUser => _map(_client.auth.currentUser);

  @override
  Future<void> signInWithEmail(String email, String password) =>
      _guard(() => _client.auth.signInWithPassword(email: email, password: password));

  @override
  Future<SignUpResult> signUpWithEmail(String email, String password) async {
    final res = await _guard(
      () => _client.auth.signUp(email: email, password: password, emailRedirectTo: Env.authRedirectUrl),
    );
    return res.session == null ? SignUpResult.needsEmailConfirmation : SignUpResult.signedIn;
  }

  @override
  Future<void> signInWithApple() => _oauth(OAuthProvider.apple);

  @override
  Future<void> signInWithGoogle() => _oauth(OAuthProvider.google);

  Future<void> _oauth(OAuthProvider provider) =>
      _guard(() => _client.auth.signInWithOAuth(provider, redirectTo: Env.authRedirectUrl));

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _client.auth.resetPasswordForEmail(email, redirectTo: Env.authRedirectUrl));

  @override
  Stream<void> passwordRecovery() =>
      _client.auth.onAuthStateChange.where((s) => s.event == AuthChangeEvent.passwordRecovery);

  @override
  Future<void> updatePassword(String password) =>
      _guard(() => _client.auth.updateUser(UserAttributes(password: password)));

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on AuthApiException catch (e) {
      if (e.code == 'invalid_credentials') {
        throw const AuthFailure(AuthFailureKind.invalidCredentials);
      }
      throw const AuthFailure(AuthFailureKind.unknown);
    } on AuthException {
      throw const AuthFailure(AuthFailureKind.unknown);
    }
  }
}

/// Utilisé quand l'application est lancée sans `SUPABASE_URL` : l'interface
/// reste navigable et chaque tentative de connexion explique le problème.
class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  @override
  Stream<AppUser?> authStateChanges() => Stream.value(null);
  @override
  AppUser? get currentUser => null;

  Never _fail() => throw const AuthFailure(AuthFailureKind.notConfigured);

  @override
  Future<void> signInWithEmail(String email, String password) async => _fail();
  @override
  Future<SignUpResult> signUpWithEmail(String email, String password) async => _fail();
  @override
  Future<void> signInWithApple() async => _fail();
  @override
  Future<void> signInWithGoogle() async => _fail();
  @override
  Future<void> signOut() async {}
  @override
  Future<void> sendPasswordReset(String email) async => _fail();
  @override
  Stream<void> passwordRecovery() => const Stream.empty();
  @override
  Future<void> updatePassword(String password) async => _fail();
}
