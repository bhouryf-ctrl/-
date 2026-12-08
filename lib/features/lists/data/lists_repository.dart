import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/models.dart';

abstract interface class ListsRepository {
  Future<List<Category>> categories();
  Stream<List<ShoppingList>> watchLists(String householdId);

  /// [id] : fourni par la file hors-ligne, sinon choisi par le serveur.
  Future<ShoppingList> createList(String householdId, String title, {String? id});
  Future<void> renameList(String listId, String title);

  /// Supprime la liste et ses articles (pour le foyer entier).
  Future<void> deleteList(String listId);
  Stream<List<ListItem>> watchItems(String listId);
  Future<void> saveItem(ListItem item, {required String householdId});
  Future<void> deleteItem(String itemId);

  /// Mode courses : article trouvé, manquant, ou remis à chercher.
  /// [changedAt] : moment du geste sur le téléphone (la dernière modification gagne).
  Future<void> setItemStatus(String itemId, ItemStatus status, {DateTime? changedAt});

  /// Statut de la liste ; `shopperId` quand les courses commencent.
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId});

  /// Trace d'un scan de vérification (table `scans`).
  Future<void> recordScan({required String itemId, required String barcode, required String verdict, String? id});

  /// Articles déjà achetés (trouvés ou remplacés) du foyer, listes récentes d'abord (F12).
  Future<List<ListItem>> boughtItems(String householdId);

  /// Produit déjà connu du foyer pour ce code-barres (vérification sans réseau).
  Future<ProductDetails?> productByBarcode(String barcode);

  /// Oublie les données gardées sur le téléphone (déconnexion, suppression du compte).
  Future<void> clearLocal();

  /// Dépose une photo dans `item-photos/<householdId>/…` et renvoie son chemin.
  Future<String> uploadPhoto(String householdId, Uint8List bytes);
  Future<String> photoUrl(String path);
}

/// Accès direct au serveur, utilisé par la copie locale pour se synchroniser.
abstract interface class RemoteListsRepository implements ListsRepository {
  /// Tous les articles visibles (ceux du foyer, grâce à la Row Level Security).
  Stream<List<ListItem>> watchHouseholdItems();

  /// Enregistre un article dont l'id a été choisi sur le téléphone.
  Future<void> pushItem(ListItem item, {required String householdId, required bool isNew, DateTime? changedAt});
}

class SupabaseListsRepository implements RemoteListsRepository {
  SupabaseListsRepository(this._db);
  final SupabaseClient _db;
  static const _bucket = 'item-photos';
  final _urlCache = <String, (String, DateTime)>{};

  @override
  Future<List<Category>> categories() async {
    final rows = await _db.from('categories').select().order('sort_order');
    return rows.map(Category.fromRow).toList();
  }

  @override
  // Pas de filtre côté Realtime : un flux filtré ne reçoit pas les suppressions. Le serveur (RLS) ne renvoie
  // déjà que les listes du foyer ; on filtre ici par sécurité.
  Stream<List<ShoppingList>> watchLists(String householdId) => _db
      .from('shopping_lists')
      .stream(primaryKey: ['id'])
      .order('updated_at')
      .map(
        (rows) => [
          for (final r in rows)
            if (r['household_id'] == householdId) ShoppingList.fromRow(r),
        ],
      );

  @override
  Future<ShoppingList> createList(String householdId, String title, {String? id}) async {
    final row = await _db
        .from('shopping_lists')
        .upsert({'id': ?id, 'household_id': householdId, 'title': title.trim(), 'created_by': _db.auth.currentUser?.id})
        .select()
        .single();
    return ShoppingList.fromRow(row);
  }

  @override
  // Même raison : sans filtre Realtime, un article supprimé disparaît tout de suite de l'écran.
  Stream<List<ListItem>> watchItems(String listId) => _db
      .from('list_items')
      .stream(primaryKey: ['id'])
      .map(
        (rows) => [
          for (final r in rows)
            if (r['list_id'] == listId) r,
        ],
      )
      .asyncMap(_withProducts);

  @override
  Stream<List<ListItem>> watchHouseholdItems() =>
      _db.from('list_items').stream(primaryKey: ['id']).asyncMap(_withProducts);

  Future<List<ListItem>> _withProducts(List<Map<String, dynamic>> rows) async {
    final ids = {for (final r in rows) r['product_id']}.whereType<String>().toList();
    final products = ids.isEmpty
        ? const <String, ProductDetails>{}
        : {
            for (final p in await _db.from('products').select().inFilter('id', ids))
              p['id'] as String: ProductDetails.fromRow(p),
          };
    return [for (final r in rows) ListItem.fromRow(r, product: products[r['product_id']])];
  }

  @override
  Future<void> saveItem(ListItem item, {required String householdId}) =>
      pushItem(item, householdId: householdId, isNew: item.id == null);

  @override
  Future<void> pushItem(ListItem item, {required String householdId, required bool isNew, DateTime? changedAt}) async {
    String? productId = item.product.id;
    final p = item.product;
    // Produit trouvé par lookup-product (catalogue ou foyer) : on le lie tel quel.
    if (!(p.isLookedUp && productId != null) && !p.isEmpty) {
      final productRow = {
        'household_id': householdId,
        'source': 'manual',
        'name': item.label.trim(),
        'brand': p.brand,
        'variant': p.variant,
        'size_value': p.sizeValue,
        'size_unit': p.sizeUnit,
        'image_url': p.imageUrl,
      };
      final existing = productId == null
          ? null
          : await _db.from('products').select('source, household_id').eq('id', productId).maybeSingle();
      final ownManual = existing != null && existing['source'] == 'manual' && existing['household_id'] == householdId;
      if (ownManual) {
        await _db.from('products').update(productRow).eq('id', productId!);
      } else {
        final row = await _db.from('products').insert(productRow).select('id').single();
        productId = row['id'] as String;
      }
    }

    final row = {...item.toRow(productId: productId), 'changed_at': changedAt?.toUtc().toIso8601String()};
    if (isNew) {
      try {
        await _db.from('list_items').insert({...row, 'id': ?item.id, 'created_by': _db.auth.currentUser?.id});
        return;
      } on PostgrestException catch (e) {
        // Déjà reçu lors d'un envoi précédent (réseau coupé avant la réponse).
        if (e.code != '23505' || item.id == null) rethrow;
      }
    }
    await _db.from('list_items').update(row).eq('id', item.id!);
  }

  @override
  Future<void> deleteItem(String itemId) async =>
      await _db.from('list_items').delete().eq('id', itemId);

  @override
  Future<void> renameList(String listId, String title) async =>
      await _db.from('shopping_lists').update({'title': title.trim()}).eq('id', listId);

  @override
  Future<void> deleteList(String listId) async =>
      await _db.from('shopping_lists').delete().eq('id', listId);

  @override
  Future<void> setItemStatus(String itemId, ItemStatus status, {DateTime? changedAt}) async => await _db
      .from('list_items')
      .update({'status': status.name, 'changed_at': (changedAt ?? DateTime.now()).toUtc().toIso8601String()})
      .eq('id', itemId);

  @override
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId}) async =>
      await _db.from('shopping_lists').update({'status': status.name, 'shopper_id': ?shopperId}).eq('id', listId);

  @override
  Future<void> recordScan({required String itemId, required String barcode, required String verdict, String? id}) async =>
      await _db.from('scans').upsert({
        'id': ?id,
        'item_id': itemId,
        'barcode': barcode,
        'verdict': verdict,
        'scanned_by': _db.auth.currentUser?.id,
      }, ignoreDuplicates: true);

  @override
  Future<List<ListItem>> boughtItems(String householdId) async {
    final lists = await _db
        .from('shopping_lists')
        .select('id')
        .eq('household_id', householdId)
        .order('updated_at', ascending: false);
    final ids = [for (final l in lists) l['id'] as String];
    if (ids.isEmpty) return const [];
    final rows = await _db.from('list_items').select().inFilter('list_id', ids).inFilter('status', [
      'found',
      'substituted',
    ]);
    final items = await _withProducts(rows);
    return items..sort((a, b) => ids.indexOf(a.listId).compareTo(ids.indexOf(b.listId)));
  }

  @override
  Future<ProductDetails?> productByBarcode(String barcode) async {
    final row = await _db.from('products').select().eq('barcode', barcode).limit(1).maybeSingle();
    return row == null ? null : ProductDetails.fromRow(row);
  }

  @override
  Future<void> clearLocal() async {}

  @override
  Future<String> uploadPhoto(String householdId, Uint8List bytes) async {
    final path = '$householdId/${DateTime.now().microsecondsSinceEpoch}.jpg';
    await _db.storage
        .from(_bucket)
        .uploadBinary(path, bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));
    return path;
  }

  @override
  Future<String> photoUrl(String path) async {
    final cached = _urlCache[path];
    if (cached != null && cached.$2.isAfter(DateTime.now())) return cached.$1;
    final url = await _db.storage.from(_bucket).createSignedUrl(path, 3600);
    _urlCache[path] = (url, DateTime.now().add(const Duration(minutes: 50)));
    return url;
  }
}
