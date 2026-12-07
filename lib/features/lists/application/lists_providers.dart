import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../households/application/household_providers.dart';
import '../data/lists_repository.dart';
import '../domain/models.dart';

final listsRepositoryProvider = Provider<ListsRepository>(
  (ref) => SupabaseListsRepository(Supabase.instance.client),
);

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(listsRepositoryProvider).categories(),
);

/// Listes du foyer, synchronisées en temps réel, les plus récentes d'abord.
final householdListsProvider = StreamProvider<List<ShoppingList>>((ref) {
  final householdId = ref.watch(householdIdProvider).value;
  if (householdId == null) return Stream.value(const []);
  return ref
      .watch(listsRepositoryProvider)
      .watchLists(householdId)
      .map((l) => [...l]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));
});

/// Articles d'une liste, synchronisés en temps réel (F02).
final listItemsProvider = StreamProvider.family<List<ListItem>, String>(
  (ref, listId) => ref.watch(listsRepositoryProvider).watchItems(listId),
);
