import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/models.dart';

abstract interface class ListsRepository {
  Future<List<Category>> categories();
  Stream<List<ShoppingList>> watchLists(String householdId);
  Future<ShoppingList> createList(String householdId, String title);
  Stream<List<ListItem>> watchItems(String listId);
  Future<void> saveItem(ListItem item, {required String householdId});
  Future<void> deleteItem(String itemId);

  /// Mode courses : article trouvé, manquant, ou remis à chercher.
  Future<void> setItemStatus(String itemId, ItemStatus status);

  /// Statut de la liste ; `shopperId` quand les courses commencent.
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId});

  /// Trace d'un scan de vérification (table `scans`).
  Future<void> recordScan({required String itemId, required String barcode, required String verdict});

  /// Dépose une photo dans `item-photos/<householdId>/…` et renvoie son chemin.
  Future<String> uploadPhoto(String householdId, Uint8List bytes);
  Future<String> photoUrl(String path);
}

class SupabaseListsRepository implements ListsRepository {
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
  Stream<List<ShoppingList>> watchLists(String householdId) => _db
      .from('shopping_lists')
      .stream(primaryKey: ['id'])
      .eq('household_id', householdId)
      .order('updated_at')
      .map((rows) => rows.map(ShoppingList.fromRow).toList());

  @override
  Future<ShoppingList> createList(String householdId, String title) async {
    final row = await _db
        .from('shopping_lists')
        .insert({
          'household_id': householdId,
          'title': title.trim(),
          'created_by': _db.auth.currentUser?.id,
        })
        .select()
        .single();
    return ShoppingList.fromRow(row);
  }

  @override
  Stream<List<ListItem>> watchItems(String listId) => _db
      .from('list_items')
      .stream(primaryKey: ['id'])
      .eq('list_id', listId)
      .asyncMap((rows) async {
        final ids = {for (final r in rows) r['product_id']}.whereType<String>().toList();
        final products = ids.isEmpty
            ? const <String, ProductDetails>{}
            : {
                for (final p in await _db.from('products').select().inFilter('id', ids))
                  p['id'] as String: ProductDetails.fromRow(p)
              };
        return [
          for (final r in rows) ListItem.fromRow(r, product: products[r['product_id']]),
        ];
      });

  @override
  Future<void> saveItem(ListItem item, {required String householdId}) async {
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
      final ownManual = existing != null &&
          existing['source'] == 'manual' &&
          existing['household_id'] == householdId;
      if (ownManual) {
        await _db.from('products').update(productRow).eq('id', productId!);
      } else {
        final row = await _db.from('products').insert(productRow).select('id').single();
        productId = row['id'] as String;
      }
    }

    final row = item.toRow(productId: productId);
    if (item.id == null) {
      await _db.from('list_items').insert({...row, 'created_by': _db.auth.currentUser?.id});
    } else {
      await _db.from('list_items').update(row).eq('id', item.id!);
    }
  }

  @override
  Future<void> deleteItem(String itemId) => _db.from('list_items').delete().eq('id', itemId);

  @override
  Future<void> setItemStatus(String itemId, ItemStatus status) =>
      _db.from('list_items').update({'status': status.name}).eq('id', itemId);

  @override
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId}) =>
      _db.from('shopping_lists').update({
        'status': status.name,
        'shopper_id': ?shopperId,
      }).eq('id', listId);

  @override
  Future<void> recordScan({required String itemId, required String barcode, required String verdict}) =>
      _db.from('scans').insert({
        'item_id': itemId,
        'barcode': barcode,
        'verdict': verdict,
        'scanned_by': _db.auth.currentUser?.id,
      });

  @override
  Future<String> uploadPhoto(String householdId, Uint8List bytes) async {
    final path = '$householdId/${DateTime.now().microsecondsSinceEpoch}.jpg';
    await _db.storage.from(_bucket).uploadBinary(path, bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg'));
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
