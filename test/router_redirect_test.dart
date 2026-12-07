import 'package:alqadhiya/core/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authRedirect', () {
    test('un visiteur non connecté est envoyé vers la connexion', () {
      expect(authRedirect(signedIn: false, location: Routes.lists), Routes.signIn);
      expect(authRedirect(signedIn: false, location: Routes.settings), Routes.signIn);
      expect(authRedirect(signedIn: false, location: Routes.signIn), isNull);
    });

    test('un utilisateur connecté quitte l’écran de connexion', () {
      expect(authRedirect(signedIn: true, location: Routes.signIn), Routes.lists);
      expect(authRedirect(signedIn: true, location: Routes.lists), isNull);
    });
  });
}
