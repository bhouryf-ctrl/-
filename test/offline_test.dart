import 'dart:async';

import 'package:alqadhiya/core/local/local_db.dart';
import 'package:alqadhiya/features/lists/data/offline_lists_repository.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class Rig {
  Rig() {
    remote = FakeListsRepository();
    db = LocalDb(NativeDatabase.memory());
    repo = OfflineListsRepository(db, remote, connectivity: net.stream, retryEvery: const Duration(hours: 1),
        clock: () => now);
  }
  late final FakeListsRepository remote;
  late final LocalDb db;
  late final OfflineListsRepository repo;
  final net = StreamController<bool>.broadcast();
  DateTime now = DateTime.utc(2026, 12, 7, 10);

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    await repo.flushNow();
  }

  Future<void> dispose() async {
    await repo.dispose();
    await db.close();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('serveur → téléphone : la liste et ses articles se lisent sans réseau', () async {
    final r = Rig();
    final l = await r.remote.createList('h1', 'قضية السبت');
    await r.remote.saveItem(ListItem(listId: l.id, label: 'ماء', categoryId: 'c-other'), householdId: 'h1');
    final lists = await r.repo.watchLists('h1').firstWhere((x) => x.isNotEmpty);
    expect(lists.single.title, 'قضية السبت');
    final items = await r.repo.watchItems(l.id).firstWhere((x) => x.isNotEmpty);
    expect(items.single.label, 'ماء');

    // Coupure : la base locale répond toujours.
    r.remote.offline = true;
    r.net.add(false);
    await r.settle();
    expect((await r.repo.watchItems(l.id).first).single.label, 'ماء');
    expect(r.repo.syncState.online, isFalse);
    await r.dispose();
  });

  test('sans réseau : modifications gardées dans l\'ordre, envoyées au retour', () async {
    final r = Rig();
    final l = await r.remote.createList('h1', 'قضية');
    await r.repo.watchLists('h1').firstWhere((x) => x.isNotEmpty);
    r.remote.offline = true;

    await r.repo.saveItem(ListItem(listId: l.id, label: 'طماطم', quantity: 2, unit: ItemUnit.kg), householdId: 'h1');
    final local = (await r.repo.watchItems(l.id).firstWhere((x) => x.isNotEmpty)).single;
    expect(local.id, isNotNull);
    // Deuxième modification avant l'envoi : une seule part.
    await r.repo.saveItem(
        ListItem(id: local.id, listId: l.id, label: 'طماطم', quantity: 3, unit: ItemUnit.kg), householdId: 'h1');
    await r.repo.setItemStatus(local.id!, ItemStatus.found);
    await r.repo.recordScan(itemId: local.id!, barcode: '123', verdict: 'match');
    await r.settle();
    expect(r.repo.syncState, const SyncState(online: false, pending: 3));
    expect((await r.repo.watchItems(l.id).first).single.status, ItemStatus.found);
    expect(r.remote.items, isEmpty);

    r.remote.offline = false;
    r.net.add(true);
    await r.settle();
    expect(r.repo.syncState, const SyncState(online: true, pending: 0));
    expect(r.remote.pushed, ['save طماطم', 'status found']);
    final server = r.remote.items.single;
    expect((server.id, server.quantity, server.status), (local.id, 3, ItemStatus.found));
    expect(r.remote.scans.single, (local.id, '123', 'match'));
    await r.dispose();
  });

  test('article ajouté puis supprimé sans réseau : rien ne part', () async {
    final r = Rig();
    final l = await r.remote.createList('h1', 'قضية');
    await r.repo.watchLists('h1').firstWhere((x) => x.isNotEmpty);
    r.remote.offline = true;
    await r.repo.saveItem(ListItem(listId: l.id, label: 'خبز'), householdId: 'h1');
    final id = (await r.repo.watchItems(l.id).firstWhere((x) => x.isNotEmpty)).single.id!;
    await r.repo.deleteItem(id);
    await r.settle();
    expect(r.repo.syncState.pending, 0);
    r.remote.offline = false;
    r.net.add(true);
    await r.settle();
    expect(r.remote.pushed, isEmpty);
    await r.dispose();
  });

  test('conflit : la modification en retard ne remet pas « à chercher » un article trouvé', () async {
    final r = Rig();
    final l = await r.remote.createList('h1', 'قضية');
    await r.remote.saveItem(ListItem(listId: l.id, label: 'حليب'), householdId: 'h1');
    final id = r.remote.items.single.id!;
    await r.repo.watchLists('h1').firstWhere((x) => x.isNotEmpty);
    await r.repo.watchItems(l.id).firstWhere((x) => x.isNotEmpty);

    // Téléphone A, sans réseau à 10:00 : remet l'article à chercher.
    r.remote.offline = true;
    await r.repo.setItemStatus(id, ItemStatus.pending);
    // Téléphone B (serveur), à 10:10 : trouvé en rayon.
    r.remote.offline = false;
    await r.remote.setItemStatus(id, ItemStatus.found, changedAt: DateTime.utc(2026, 12, 7, 10, 10));
    r.net.add(true);
    await r.settle();
    expect(r.remote.items.single.status, ItemStatus.found);
    // La copie locale suit le serveur une fois la file vide.
    expect((await r.repo.watchItems(l.id).firstWhere((x) => x.single.status == ItemStatus.found)).single.status,
        ItemStatus.found);
    await r.dispose();
  });

  test('favoris et produits connus se lisent dans la base locale', () async {
    final r = Rig();
    final l = await r.remote.createList('h1', 'قضية');
    await r.remote.saveItem(
        ListItem(listId: l.id, label: 'ماء', status: ItemStatus.found,
            product: const ProductDetails(brand: 'Safia', barcode: '619')),
        householdId: 'h1');
    await r.repo.watchLists('h1').firstWhere((x) => x.isNotEmpty);
    await r.repo.watchItems(l.id).firstWhere((x) => x.isNotEmpty);
    expect((await r.repo.boughtItems('h1')).single.label, 'ماء');
    expect((await r.repo.productByBarcode('619'))?.brand, 'Safia');
    expect(await r.repo.productByBarcode('000'), isNull);
    await r.repo.clearLocal();
    expect(await r.repo.boughtItems('h1'), isEmpty);
    await r.dispose();
  });

  test('catégories gardées pour le hors-ligne', () async {
    final r = Rig();
    expect((await r.repo.categories()).length, testCategories.length);
    final offline = OfflineListsRepository(r.db, _BrokenCategories());
    expect((await offline.categories()).map((c) => c.slug), testCategories.map((c) => c.slug));
    await offline.dispose();
    await r.dispose();
  });
}

class _BrokenCategories extends FakeListsRepository {
  @override
  Future<List<Category>> categories() async => throw TimeoutException('réseau');
}
