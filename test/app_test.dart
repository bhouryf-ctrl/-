import 'dart:async';

import 'package:alqadhiya/app.dart';
import 'package:alqadhiya/features/auth/application/auth_providers.dart';
import 'package:alqadhiya/features/auth/data/auth_repository.dart';
import 'package:alqadhiya/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Faux dépôt : connexion réussie avec n'importe quel mot de passe valide.
class FakeAuthRepository implements AuthRepository {
  final _ctrl = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  Stream<AppUser?> authStateChanges() => _ctrl.stream;
  @override
  AppUser? get currentUser => _user;
  @override
  Future<void> signInWithEmail(String email, String password) async {
    _user = AppUser(id: 'u1', email: email);
    _ctrl.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _ctrl.add(null);
  }

  @override
  Future<SignUpResult> signUpWithEmail(String e, String p) async =>
      SignUpResult.needsEmailConfirmation;
  @override
  Future<void> signInWithApple() async {}
  @override
  Future<void> signInWithGoogle() async {}
}

Widget appWith(AuthRepository repo) => ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: const AlQadhiyaApp(),
    );

final ar = lookupAppLocalizations(appLocale);

void main() {
  testWidgets('l’application démarre en arabe, de droite à gauche',
      (tester) async {
    await tester.pumpWidget(appWith(const UnconfiguredAuthRepository()));
    await tester.pumpAndSettle();

    expect(find.text(ar.signInTitle), findsOneWidget);
    final ctx = tester.element(find.text(ar.signInTitle));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(Localizations.localeOf(ctx), appLocale);
  });

  testWidgets('le formulaire refuse un e-mail invalide', (tester) async {
    await tester.pumpWidget(appWith(const UnconfiguredAuthRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('email')), 'pas-un-email');
    await tester.enterText(find.byKey(const Key('password')), '123');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    expect(find.text(ar.emailInvalid), findsOneWidget);
    expect(find.text(ar.passwordTooShort(6)), findsOneWidget);
  });

  testWidgets('sans Supabase, un message explique que le serveur manque',
      (tester) async {
    await tester.pumpWidget(appWith(const UnconfiguredAuthRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('email')), 'a@b.tn');
    await tester.enterText(find.byKey(const Key('password')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    expect(find.text(ar.backendNotConfigured), findsOneWidget);
  });

  testWidgets('connexion puis déconnexion redirigent correctement',
      (tester) async {
    final repo = FakeAuthRepository();
    await tester.pumpWidget(appWith(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('email')), 'a@b.tn');
    await tester.enterText(find.byKey(const Key('password')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text(ar.listsTitle), findsOneWidget);

    await tester.tap(find.byTooltip(ar.settingsTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.signOut));
    await tester.pumpAndSettle();
    expect(find.text(ar.signInTitle), findsOneWidget);
  });
}
