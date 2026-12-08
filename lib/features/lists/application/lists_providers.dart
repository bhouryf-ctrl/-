import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/local/local_db.dart';
import '../../households/application/household_providers.dart';
import '../data/lists_repository.dart';
import '../data/offline_lists_repository.dart';
import '../domain/models.dart';

/// Réseau disponible d'après le téléphone (Wi-Fi, données mobiles).
final connectivityProvider = Provider<Stream<bool>>(
  (ref) => Connectivity().onConnectivityChanged.map((r) => r.any((c) => c != ConnectivityResult.none)),
);

/// Base locale SQLite (Drift) du téléphone.
final localDbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb(driftDatabase(name: 'alqadhiya'));
  ref.onDispose(db.close);
  return db;
});

/// Listes et articles : base locale synchronisée avec Supabase (hors-ligne compris).
final listsRepositoryProvider = Provider<ListsRepository>((ref) {
  final remote = SupabaseListsRepository(Supabase.instance.client);
  // Sur le web : directement Supabase, sans base locale (le hors-ligne reste propre au téléphone).
  if (!Env.isSupabaseConfigured || kIsWeb) return remote;
  final repo = OfflineListsRepository(
    ref.watch(localDbProvider),
    remote,
    connectivity: ref.watch(connectivityProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// En ligne ou pas, et modifications en attente d'envoi.
final syncStateProvider = StreamProvider<SyncState>((ref) async* {
  final repo = ref.watch(listsRepositoryProvider);
  if (repo is! OfflineListsRepository) {
    yield const SyncState(online: true, pending: 0);
    return;
  }
  yield repo.syncState;
  yield* repo.syncStates;
});

/// Vrai tant qu'on n'a pas constaté de coupure.
final onlineProvider = Provider<bool>((ref) => ref.watch(syncStateProvider).value?.online ?? true);

final categoriesProvider = FutureProvider<List<Category>>((ref) => ref.watch(listsRepositoryProvider).categories());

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
