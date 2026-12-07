import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/households/presentation/household_screen.dart';
import '../../features/lists/presentation/lists_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

abstract final class Routes {
  static const signIn = '/sign-in';
  static const household = '/household';
  static const lists = '/lists';
  static const settings = '/settings';
}

/// Suit l'utilisateur connecté et prévient le routeur à chaque changement.
class AuthListenable extends ChangeNotifier {
  AuthListenable(AuthRepository repo) : _user = repo.currentUser {
    _sub = repo.authStateChanges().listen((u) {
      if (u?.id == _user?.id) return;
      _user = u;
      notifyListeners();
    });
  }

  late final StreamSubscription<AppUser?> _sub;
  AppUser? _user;
  bool get isSignedIn => _user != null;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Redirection pure, testée séparément.
String? authRedirect({required bool signedIn, required String location}) {
  final onSignIn = location == Routes.signIn;
  if (!signedIn) return onSignIn ? null : Routes.signIn;
  if (onSignIn) return Routes.lists;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = AuthListenable(ref.watch(authRepositoryProvider));
  ref.onDispose(auth.dispose);

  final router = GoRouter(
    initialLocation: Routes.lists,
    refreshListenable: auth,
    redirect: (context, state) => authRedirect(
      signedIn: auth.isSignedIn,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.household, builder: (_, _) => const HouseholdScreen()),
      GoRoute(path: Routes.lists, builder: (_, _) => const ListsScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
