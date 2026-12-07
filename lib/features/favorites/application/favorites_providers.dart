import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../households/application/household_providers.dart';
import '../../lists/application/lists_providers.dart';
import '../domain/favorites.dart';

/// Favoris retirés à la main (gardés sur le téléphone).
class HiddenFavorites extends Notifier<Set<String>> {
  static const _key = 'hidden_favorites';

  @override
  Set<String> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getStringList(_key);
      if (saved != null) state = {...state, ...saved};
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      await (await SharedPreferences.getInstance()).setStringList(_key, state.toList());
    } catch (_) {}
  }

  Future<void> hide(String key) async {
    state = {...state, key};
    await _save();
  }

  Future<void> show(String key) async {
    state = {...state}..remove(key);
    await _save();
  }
}

final hiddenFavoritesProvider = NotifierProvider<HiddenFavorites, Set<String>>(HiddenFavorites.new);

final _boughtProvider = FutureProvider.autoDispose((ref) async {
  // Recalculé quand une liste change (fin des courses, nouvel achat).
  ref.watch(householdListsProvider);
  final householdId = await ref.watch(householdIdProvider.future);
  if (householdId == null) return const <Never>[];
  return ref.watch(listsRepositoryProvider).boughtItems(householdId);
});

final favoritesProvider = FutureProvider.autoDispose<List<Favorite>>((ref) async {
  final bought = await ref.watch(_boughtProvider.future);
  return computeFavorites(bought, hidden: ref.watch(hiddenFavoritesProvider));
});
