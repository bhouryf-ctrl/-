import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint, immutable;
import 'package:uuid/uuid.dart';

import '../../../core/local/local_db.dart';
import '../domain/models.dart';
import 'lists_repository.dart';

/// État de la synchronisation, affiché dans le bandeau hors-ligne.
@immutable
class SyncState {
  const SyncState({required this.online, required this.pending});
  final bool online;

  /// Modifications faites sur le téléphone, pas encore envoyées.
  final int pending;

  @override
  bool operator ==(Object other) => other is SyncState && other.online == online && other.pending == pending;
  @override
  int get hashCode => Object.hash(online, pending);
}

/// Erreurs « pas de réseau » : la modification reste dans la file et repartira.
bool isNetworkError(Object e) {
  if (e is SocketException || e is TimeoutException) return true;
  final s = e.toString();
  return s.contains('SocketException') ||
      s.contains('ClientException') ||
      s.contains('Failed host lookup') ||
      s.contains('Connection closed') ||
      s.contains('Connection refused') ||
      s.contains('Network is unreachable') ||
      s.contains('AuthRetryableFetchException');
}

/// Listes et articles lus depuis la base locale (disponibles sans réseau) ;
/// les modifications y sont écrites tout de suite, puis envoyées au serveur
/// dans l'ordre par une file d'attente. Le temps réel de Supabase tient la
/// base locale à jour.
class OfflineListsRepository implements ListsRepository {
  OfflineListsRepository(
    this._db,
    this._remote, {
    Stream<bool>? connectivity,
    this.retryEvery = const Duration(seconds: 20),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    _connectivity = connectivity?.listen((up) {
      if (up) {
        _flush();
      } else {
        _setOnline(false);
      }
    });
    _refreshPending();
  }

  final LocalDb _db;
  final RemoteListsRepository _remote;
  final Duration retryEvery;
  final DateTime Function() _now;
  final _uuid = const Uuid();
  StreamSubscription<bool>? _connectivity;

  final _state = StreamController<SyncState>.broadcast();
  SyncState _current = const SyncState(online: true, pending: 0);
  SyncState get syncState => _current;
  Stream<SyncState> get syncStates => _state.stream;

  String? _syncedHousehold;
  final _remoteSubs = <StreamSubscription<Object?>>[];
  Timer? _retry;
  bool _flushing = false;
  bool _flushAgain = false;

  // -------------------------------------------------------------------------
  // État
  // -------------------------------------------------------------------------

  void _emit(SyncState s) {
    if (s == _current) return;
    _current = s;
    if (!_state.isClosed) _state.add(s);
  }

  void _setOnline(bool online) => _emit(SyncState(online: online, pending: _current.pending));

  Future<void> _refreshPending() async {
    final n = await (_db.selectOnly(
      _db.outbox,
    )..addColumns([_db.outbox.seq.count()])).map((r) => r.read(_db.outbox.seq.count()) ?? 0).getSingle();
    _emit(SyncState(online: _current.online, pending: n));
  }

  // -------------------------------------------------------------------------
  // Serveur → téléphone
  // -------------------------------------------------------------------------

  void _startSync(String householdId) {
    if (_syncedHousehold == householdId) return;
    _stopSync();
    _syncedHousehold = householdId;
    _subscribe(householdId);
    _flush();
  }

  void _subscribe(String householdId) {
    void onError(Object e) {
      _setOnline(false);
      // Le temps réel s'est coupé : on se réabonne un peu plus tard.
      _retry?.cancel();
      _retry = Timer(retryEvery, () {
        if (_syncedHousehold != householdId) return;
        for (final s in _remoteSubs) {
          s.cancel();
        }
        _remoteSubs.clear();
        _subscribe(householdId);
        _flush();
      });
    }

    _remoteSubs
      ..add(_remote.watchLists(householdId).listen(_applyLists, onError: onError))
      ..add(_remote.watchHouseholdItems().listen(_applyItems, onError: onError));
  }

  void _resubscribe() {
    final householdId = _syncedHousehold;
    if (householdId == null) return;
    for (final s in _remoteSubs) {
      s.cancel();
    }
    _remoteSubs.clear();
    _subscribe(householdId);
  }

  void _stopSync() {
    for (final s in _remoteSubs) {
      s.cancel();
    }
    _remoteSubs.clear();
    _syncedHousehold = null;
  }

  /// Listes et articles qui ont des modifications locales pas encore envoyées.
  Future<Set<String>> _pendingTargets() async => (await _db.select(_db.outbox).get()).map((o) => o.target).toSet();

  Future<void> _applyLists(List<ShoppingList> lists) async {
    final householdId = _syncedHousehold;
    if (householdId == null) return;
    final pending = await _pendingTargets();
    await _db.transaction(() async {
      await (_db.delete(
        _db.localLists,
      )..where((l) => l.householdId.equals(householdId) & l.id.isNotIn([...lists.map((x) => x.id), ...pending]))).go();
      for (final l in lists.where((l) => !pending.contains(l.id))) {
        await _db.into(_db.localLists).insertOnConflictUpdate(_listRow(l));
      }
    });
    _setOnline(true);
    _flush();
  }

  Future<void> _applyItems(List<ListItem> items) async {
    final pending = await _pendingTargets();
    await _db.transaction(() async {
      await (_db.delete(_db.localItems)..where((i) => i.id.isNotIn([...items.map((x) => x.id!), ...pending]))).go();
      for (final i in items.where((i) => !pending.contains(i.id))) {
        await _db.into(_db.localItems).insertOnConflictUpdate(_itemRow(i));
      }
    });
    _setOnline(true);
  }

  LocalListsCompanion _listRow(ShoppingList l) => LocalListsCompanion.insert(
    id: l.id,
    householdId: l.householdId,
    title: l.title,
    status: l.status.name,
    shopperId: Value(l.shopperId),
    updatedAt: l.updatedAt,
  );

  LocalItemsCompanion _itemRow(ListItem i) => LocalItemsCompanion.insert(
    id: i.id!,
    listId: i.listId,
    status: i.status.name,
    barcode: Value(i.product.barcode),
    data: jsonEncode(i.toLocalJson()),
  );

  ShoppingList _list(LocalList r) => ShoppingList(
    id: r.id,
    householdId: r.householdId,
    title: r.title,
    status: ListStatus.values.firstWhere((s) => s.name == r.status, orElse: () => ListStatus.draft),
    updatedAt: r.updatedAt,
    shopperId: r.shopperId,
  );

  ListItem _item(LocalItem r) => ListItem.fromLocalJson(jsonDecode(r.data) as Map<String, dynamic>);

  // -------------------------------------------------------------------------
  // Téléphone → serveur : file d'attente
  // -------------------------------------------------------------------------

  Future<void> _enqueue(String kind, String target, Map<String, dynamic> payload, {bool merge = false}) async {
    if (merge) {
      // Deux modifications du même article avant l'envoi : on n'envoie que la dernière.
      final previous =
          await (_db.select(_db.outbox)
                ..where((o) => o.kind.equals(kind) & o.target.equals(target))
                ..orderBy([(o) => OrderingTerm.desc(o.seq)])
                ..limit(1))
              .getSingleOrNull();
      if (previous != null) {
        final old = jsonDecode(previous.payload) as Map<String, dynamic>;
        await (_db.update(_db.outbox)..where((o) => o.seq.equals(previous.seq))).write(
          OutboxCompanion(
            payload: Value(jsonEncode({...payload, 'isNew': old['isNew'] == true || payload['isNew'] == true})),
          ),
        );
        unawaited(_flush());
        return;
      }
    }
    await _db
        .into(_db.outbox)
        .insert(OutboxCompanion.insert(kind: kind, target: target, payload: jsonEncode(payload), createdAt: _now()));
    await _refreshPending();
    unawaited(_flush());
  }

  Future<void> _send(OutboxData op) async {
    final p = jsonDecode(op.payload) as Map<String, dynamic>;
    DateTime? at(String k) => p[k] == null ? null : DateTime.parse(p[k] as String);
    switch (op.kind) {
      case 'createList':
        await _remote.createList(p['householdId'] as String, p['title'] as String, id: op.target);
      case 'saveItem':
        await _remote.pushItem(
          ListItem.fromLocalJson((p['item'] as Map).cast<String, dynamic>()),
          householdId: p['householdId'] as String,
          isNew: p['isNew'] == true,
          changedAt: at('changedAt'),
        );
      case 'deleteItem':
        await _remote.deleteItem(op.target);
      case 'renameList':
        await _remote.renameList(op.target, p['title'] as String);
      case 'deleteList':
        await _remote.deleteList(op.target);
      case 'itemStatus':
        await _remote.setItemStatus(
          op.target,
          ItemStatus.values.byName(p['status'] as String),
          changedAt: at('changedAt'),
        );
      case 'listStatus':
        await _remote.setListStatus(
          op.target,
          ListStatus.values.byName(p['status'] as String),
          shopperId: p['shopperId'] as String?,
        );
      case 'scan':
        await _remote.recordScan(
          id: p['id'] as String,
          itemId: op.target,
          barcode: p['barcode'] as String,
          verdict: p['verdict'] as String,
        );
    }
  }

  Future<void> _flush() async {
    if (_flushing) {
      _flushAgain = true;
      return;
    }
    _flushing = true;
    var sent = false;
    try {
      do {
        _flushAgain = false;
        while (true) {
          final op =
              await (_db.select(_db.outbox)
                    ..orderBy([(o) => OrderingTerm.asc(o.seq)])
                    ..limit(1))
                  .getSingleOrNull();
          if (op == null) break;
          try {
            await _send(op);
          } catch (e) {
            if (isNetworkError(e)) {
              _setOnline(false);
              _retry?.cancel();
              _retry = Timer(retryEvery, _flush);
              return;
            }
            // Refus du serveur (article supprimé entre-temps, droits) : on n'insiste pas.
            debugPrint('Modification abandonnée (${op.kind}) : $e');
          }
          await (_db.delete(_db.outbox)..where((o) => o.seq.equals(op.seq))).go();
          await _refreshPending();
          _setOnline(true);
          sent = true;
        }
      } while (_flushAgain);
    } finally {
      _flushing = false;
    }
    // Une modification périmée est ignorée sans événement temps réel : on relit
    // l'état du serveur pour que la copie locale le suive.
    if (sent) _resubscribe();
  }

  /// Relance l'envoi tout de suite (retour du réseau, tests).
  Future<void> flushNow() => _flush();

  // -------------------------------------------------------------------------
  // ListsRepository
  // -------------------------------------------------------------------------

  @override
  Future<List<Category>> categories() async {
    try {
      final fresh = await _remote.categories().timeout(const Duration(seconds: 8));
      await _db
          .into(_db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(
              key: 'categories',
              value: jsonEncode([
                for (final c in fresh) {'id': c.id, 'slug': c.slug, 'name_ar': c.nameAr, 'sort_order': c.sortOrder},
              ]),
            ),
          );
      return fresh;
    } catch (e) {
      final cached = await (_db.select(_db.keyValues)..where((k) => k.key.equals('categories'))).getSingleOrNull();
      if (cached == null) rethrow;
      return [for (final c in jsonDecode(cached.value) as List) Category.fromRow((c as Map).cast<String, dynamic>())];
    }
  }

  @override
  Stream<List<ShoppingList>> watchLists(String householdId) {
    _startSync(householdId);
    return (_db.select(
      _db.localLists,
    )..where((l) => l.householdId.equals(householdId))).watch().map((rows) => rows.map(_list).toList());
  }

  @override
  Future<ShoppingList> createList(String householdId, String title, {String? id}) async {
    final l = ShoppingList(
      id: id ?? _uuid.v4(),
      householdId: householdId,
      title: title.trim(),
      status: ListStatus.draft,
      updatedAt: _now(),
    );
    await _db.into(_db.localLists).insert(_listRow(l));
    await _enqueue('createList', l.id, {'householdId': householdId, 'title': l.title});
    return l;
  }

  @override
  Stream<List<ListItem>> watchItems(String listId) => (_db.select(
    _db.localItems,
  )..where((i) => i.listId.equals(listId))).watch().map((rows) => rows.map(_item).toList());

  @override
  Future<void> saveItem(ListItem item, {required String householdId}) async {
    final isNew = item.id == null;
    final saved = isNew ? item.copyWith(id: _uuid.v4()) : item;
    // Une modification de la fiche ne change jamais le statut en rayon.
    final current = isNew
        ? null
        : await (_db.select(_db.localItems)..where((i) => i.id.equals(saved.id!))).getSingleOrNull();
    final local = current == null ? saved : saved.copyWith(status: _item(current).status);
    await _db.into(_db.localItems).insertOnConflictUpdate(_itemRow(local));
    await _enqueue('saveItem', saved.id!, {
      'item': saved.toLocalJson(),
      'householdId': householdId,
      'isNew': isNew,
      'changedAt': _now().toUtc().toIso8601String(),
    }, merge: true);
  }

  @override
  Future<void> renameList(String listId, String title) async {
    await (_db.update(_db.localLists)..where((l) => l.id.equals(listId))).write(
      LocalListsCompanion(title: Value(title.trim()), updatedAt: Value(_now())),
    );
    final pendingCreate = await (_db.select(
      _db.outbox,
    )..where((o) => o.target.equals(listId) & o.kind.equals('createList'))).getSingleOrNull();
    if (pendingCreate != null) {
      // Liste pas encore envoyée : on corrige directement sa création.
      final p = jsonDecode(pendingCreate.payload) as Map<String, dynamic>;
      await (_db.update(_db.outbox)..where((o) => o.seq.equals(pendingCreate.seq))).write(
        OutboxCompanion(payload: Value(jsonEncode({...p, 'title': title.trim()}))),
      );
      return;
    }
    await _enqueue('renameList', listId, {'title': title.trim()}, merge: true);
  }

  @override
  Future<void> deleteList(String listId) async {
    final itemIds = [
      for (final r in await (_db.select(_db.localItems)..where((i) => i.listId.equals(listId))).get()) r.id,
    ];
    await (_db.delete(_db.localItems)..where((i) => i.listId.equals(listId))).go();
    await (_db.delete(_db.localLists)..where((l) => l.id.equals(listId))).go();
    final neverSent = await (_db.select(
      _db.outbox,
    )..where((o) => o.target.equals(listId) & o.kind.equals('createList'))).getSingleOrNull();
    // Plus rien à envoyer pour cette liste ni ses articles.
    await (_db.delete(_db.outbox)..where((o) => o.target.isIn([listId, ...itemIds]))).go();
    if (neverSent != null) {
      await _refreshPending();
    } else {
      await _enqueue('deleteList', listId, const {});
    }
  }

  @override
  Future<void> deleteItem(String itemId) async {
    await (_db.delete(_db.localItems)..where((i) => i.id.equals(itemId))).go();
    final ops = await (_db.select(_db.outbox)..where((o) => o.target.equals(itemId))).get();
    final neverSent = ops.any((o) => o.kind == 'saveItem' && (jsonDecode(o.payload) as Map)['isNew'] == true);
    await (_db.delete(_db.outbox)..where((o) => o.target.equals(itemId))).go();
    if (neverSent) {
      await _refreshPending();
    } else {
      await _enqueue('deleteItem', itemId, const {});
    }
  }

  @override
  Future<void> setItemStatus(String itemId, ItemStatus status, {DateTime? changedAt}) async {
    final row = await (_db.select(_db.localItems)..where((i) => i.id.equals(itemId))).getSingleOrNull();
    if (row != null) {
      await _db.into(_db.localItems).insertOnConflictUpdate(_itemRow(_item(row).withStatus(status)));
    }
    await _enqueue('itemStatus', itemId, {
      'status': status.name,
      'changedAt': (changedAt ?? _now()).toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId}) async {
    final row = await (_db.select(_db.localLists)..where((l) => l.id.equals(listId))).getSingleOrNull();
    if (row != null) {
      await (_db.update(_db.localLists)..where((l) => l.id.equals(listId))).write(
        LocalListsCompanion(
          status: Value(status.name),
          shopperId: shopperId == null ? const Value.absent() : Value(shopperId),
          updatedAt: Value(_now()),
        ),
      );
    }
    await _enqueue('listStatus', listId, {'status': status.name, 'shopperId': shopperId});
  }

  @override
  Future<void> recordScan({required String itemId, required String barcode, required String verdict, String? id}) =>
      _enqueue('scan', itemId, {'id': id ?? _uuid.v4(), 'barcode': barcode, 'verdict': verdict});

  @override
  Future<List<ListItem>> boughtItems(String householdId) async {
    final lists =
        await (_db.select(_db.localLists)
              ..where((l) => l.householdId.equals(householdId))
              ..orderBy([(l) => OrderingTerm.desc(l.updatedAt)]))
            .get();
    final order = [for (final l in lists) l.id];
    final rows = await (_db.select(
      _db.localItems,
    )..where((i) => i.listId.isIn(order) & i.status.isIn(['found', 'substituted']))).get();
    return rows.map(_item).toList()..sort((a, b) => order.indexOf(a.listId).compareTo(order.indexOf(b.listId)));
  }

  @override
  Future<ProductDetails?> productByBarcode(String barcode) async {
    final row =
        await (_db.select(_db.localItems)
              ..where((i) => i.barcode.equals(barcode))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _item(row).product;
  }

  @override
  Future<String> uploadPhoto(String householdId, Uint8List bytes) => _remote.uploadPhoto(householdId, bytes);

  @override
  Future<String> photoUrl(String path) => _remote.photoUrl(path);

  @override
  Future<void> clearLocal() async {
    _stopSync();
    _retry?.cancel();
    await _db.clearAll();
    await _refreshPending();
  }

  Future<void> dispose() async {
    _stopSync();
    _retry?.cancel();
    await _connectivity?.cancel();
    await _state.close();
  }
}
