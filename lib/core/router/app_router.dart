import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/new_password_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/households/application/household_providers.dart';
import '../../features/households/presentation/household_screen.dart';
import '../../features/households/presentation/invite_screen.dart';
import '../../features/lists/domain/item_draft.dart';
import '../../features/lists/presentation/item_sheet_screen.dart';
import '../../features/products/presentation/add_item_flow.dart' show LookupRequest;
import '../../features/products/presentation/proposals_screen.dart';
import '../../features/lists/presentation/list_screen.dart';
import '../../features/lists/presentation/lists_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/voice/presentation/voice_screen.dart';
import '../../features/shopping/presentation/recap_screen.dart';
import '../../features/shopping/presentation/shopping_screen.dart';
import '../../features/substitutions/presentation/substitution_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';

abstract final class Routes {
  static const signIn = '/sign-in';
  static const household = '/household';
  static const invite = '/invite';
  static const lists = '/lists';
  static const settings = '/settings';
  static const newPassword = '/new-password';
  static String list(String id) => '/lists/$id';
  static String newItem(String listId) => '/lists/$listId/items/new';
  static String lookup(String listId) => '/lists/$listId/lookup';
  static String voice(String listId) => '/lists/$listId/voice';
  static String shopping(String listId) => '/lists/$listId/shopping';
  static String recap(String listId) => '/lists/$listId/recap';
  static String favorites(String listId) => '/lists/$listId/favorites';
  static String substitution(String listId, String subId) => '/lists/$listId/substitutions/$subId';
  static String item(String listId, String itemId) => '/lists/$listId/items/$itemId';
}

enum HouseholdState { loading, none, present }

/// Redirection pure, testée séparément.
String? appRedirect({required bool signedIn, required HouseholdState household, required String location}) {
  if (!signedIn) return location == Routes.signIn ? null : Routes.signIn;
  // Retour par le lien « mot de passe oublié » : on choisit d'abord le nouveau.
  if (location == Routes.newPassword) return null;
  if (location == Routes.signIn) return Routes.lists;
  if (household == HouseholdState.none && location != Routes.household) {
    return Routes.household;
  }
  if (household == HouseholdState.present && location == Routes.household) {
    return Routes.lists;
  }
  return null;
}

class _Refresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _Refresh();
  ref.onDispose(refresh.dispose);
  ref.listen(authStateProvider, (_, _) => refresh.ping());
  ref.listen(householdIdProvider, (_, _) => refresh.ping());

  HouseholdState householdState() {
    final h = ref.read(householdIdProvider);
    if (h.isLoading || h.hasError) return HouseholdState.loading;
    return h.value == null ? HouseholdState.none : HouseholdState.present;
  }

  final router = GoRouter(
    initialLocation: Routes.lists,
    refreshListenable: refresh,
    redirect: (context, state) => appRedirect(
      signedIn: ref.read(authRepositoryProvider).currentUser != null,
      household: householdState(),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.household, builder: (_, _) => const HouseholdScreen()),
      GoRoute(path: Routes.invite, builder: (_, _) => const InviteScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.newPassword, builder: (_, _) => const NewPasswordScreen()),
      GoRoute(
        path: Routes.lists,
        builder: (_, _) => const ListsScreen(),
        routes: [
          GoRoute(
            path: ':listId',
            builder: (_, s) => ListScreen(listId: s.pathParameters['listId']!),
            routes: [
              GoRoute(
                path: 'items/new',
                builder: (_, s) => ItemSheetScreen(
                  listId: s.pathParameters['listId']!,
                  draft: s.extra is ItemDraft ? s.extra! as ItemDraft : null,
                ),
              ),
              GoRoute(
                path: 'shopping',
                builder: (_, s) => ShoppingScreen(listId: s.pathParameters['listId']!),
              ),
              GoRoute(
                path: 'recap',
                builder: (_, s) => RecapScreen(listId: s.pathParameters['listId']!),
              ),
              GoRoute(
                path: 'favorites',
                builder: (_, s) => FavoritesScreen(listId: s.pathParameters['listId']!),
              ),
              GoRoute(
                path: 'substitutions/:subId',
                builder: (_, s) =>
                    SubstitutionScreen(listId: s.pathParameters['listId']!, substitutionId: s.pathParameters['subId']!),
              ),
              GoRoute(
                path: 'voice',
                builder: (_, s) => VoiceScreen(listId: s.pathParameters['listId']!),
              ),
              GoRoute(
                path: 'lookup',
                redirect: (_, s) => s.extra is LookupRequest ? null : '/lists/${s.pathParameters['listId']}',
                builder: (_, s) =>
                    ProposalsScreen(listId: s.pathParameters['listId']!, request: s.extra! as LookupRequest),
              ),
              GoRoute(
                path: 'items/:itemId',
                builder: (_, s) =>
                    ItemSheetScreen(listId: s.pathParameters['listId']!, itemId: s.pathParameters['itemId']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
