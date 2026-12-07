import 'dart:async';
import 'dart:typed_data';

import 'package:alqadhiya/features/auth/data/auth_repository.dart';
import 'package:alqadhiya/features/households/data/household_repository.dart';
import 'package:alqadhiya/features/lists/data/lists_repository.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/products/data/product_lookup_repository.dart';
import 'package:alqadhiya/features/shopping/application/shopping_providers.dart';
import 'package:alqadhiya/features/shopping/domain/verdict.dart';
import 'package:alqadhiya/features/voice/data/voice_recorder.dart';
import 'package:alqadhiya/features/voice/data/voice_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user}) : _user = user; // ignore: prefer_initializing_formals
  final _ctrl = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  Stream<AppUser?> authStateChanges() => _ctrl.stream;
  @override
  AppUser? get currentUser => _user;
  @override
  Future<void> signInWithEmail(String email, String password) async {
    _user = AppUser(id: 'u1', email: email);
    _ctrl.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _ctrl.add(null);
  }

  @override
  Future<SignUpResult> signUpWithEmail(String e, String p) async =>
      SignUpResult.needsEmailConfirmation;
  @override
  Future<void> signInWithApple() async {}
  @override
  Future<void> signInWithGoogle() async {}
}

class FakeHouseholdRepository implements HouseholdRepository {
  FakeHouseholdRepository({this.householdId});
  String? householdId;
  final validCodes = {'ABCD2345': 'h-partner'};

  @override
  Future<String?> myHouseholdId() async => householdId;

  @override
  Future<String> createHousehold(String name) async {
    if (householdId != null) throw const HouseholdFailure(HouseholdFailureKind.alreadyInHousehold);
    return householdId = 'h1';
  }

  @override
  Future<Invitation> createInvitation() async =>
      Invitation(code: 'XYZW2345', expiresAt: DateTime.utc(2026, 12, 14));

  @override
  Future<String> acceptInvitation(String code) async {
    final h = validCodes[code];
    if (h == null) throw const HouseholdFailure(HouseholdFailureKind.invitationNotFound);
    return householdId = h;
  }
}

const testCategories = [
  Category(id: 'c-leg', slug: 'legumes', nameAr: 'خضرة', sortOrder: 20),
  Category(id: 'c-fruit', slug: 'fruits', nameAr: 'غلة', sortOrder: 10),
  Category(id: 'c-bouch', slug: 'boucherie', nameAr: 'جزار', sortOrder: 30),
  Category(id: 'c-other', slug: 'other', nameAr: 'حاجات أخرى', sortOrder: 999),
];

class FakeListsRepository implements ListsRepository {
  final lists = <ShoppingList>[];
  final items = <ListItem>[];
  final _listsCtrl = StreamController<void>.broadcast();
  final _itemsCtrl = StreamController<void>.broadcast();
  int _seq = 0;

  @override
  Future<List<Category>> categories() async => testCategories;

  @override
  Stream<List<ShoppingList>> watchLists(String householdId) async* {
    yield lists.where((l) => l.householdId == householdId).toList();
    await for (final _ in _listsCtrl.stream) {
      yield lists.where((l) => l.householdId == householdId).toList();
    }
  }

  @override
  Future<ShoppingList> createList(String householdId, String title) async {
    final l = ShoppingList(
      id: 'l${++_seq}',
      householdId: householdId,
      title: title,
      status: ListStatus.draft,
      updatedAt: DateTime.now(),
    );
    lists.add(l);
    _listsCtrl.add(null);
    return l;
  }

  @override
  Stream<List<ListItem>> watchItems(String listId) async* {
    yield items.where((i) => i.listId == listId).toList();
    await for (final _ in _itemsCtrl.stream) {
      yield items.where((i) => i.listId == listId).toList();
    }
  }

  @override
  Future<void> saveItem(ListItem item, {required String householdId}) async {
    final saved = ListItem(
      id: item.id ?? 'i${++_seq}',
      listId: item.listId,
      label: item.label,
      categoryId: item.categoryId,
      quantity: item.quantity,
      unit: item.unit,
      criteria: item.criteria,
      note: item.note,
      photoPath: item.photoPath,
      maxPrice: item.maxPrice,
      substitutionRule: item.substitutionRule,
      position: item.position,
      status: item.status,
      product: item.product,
    );
    items.removeWhere((i) => i.id == saved.id);
    items.add(saved);
    _itemsCtrl.add(null);
  }

  @override
  Future<void> deleteItem(String itemId) async {
    items.removeWhere((i) => i.id == itemId);
    _itemsCtrl.add(null);
  }

  final scans = <(String, String, String)>[];

  @override
  Future<void> setItemStatus(String itemId, ItemStatus status) async {
    final i = items.indexWhere((x) => x.id == itemId);
    items[i] = items[i].withStatus(status);
    _itemsCtrl.add(null);
  }

  @override
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId}) async {
    final i = lists.indexWhere((x) => x.id == listId);
    final l = lists[i];
    lists[i] = ShoppingList(
      id: l.id,
      householdId: l.householdId,
      title: l.title,
      status: status,
      updatedAt: DateTime.now(),
      shopperId: shopperId ?? l.shopperId,
    );
    _listsCtrl.add(null);
  }

  @override
  Future<void> recordScan({required String itemId, required String barcode, required String verdict}) async =>
      scans.add((itemId, barcode, verdict));

  @override
  Future<String> uploadPhoto(String householdId, Uint8List bytes) async => '$householdId/p.jpg';
  @override
  Future<String> photoUrl(String path) async => 'https://example.invalid/$path';
}

class FakeProductLookupRepository implements ProductLookupRepository {
  /// Propositions renvoyées à chaque appel successif de [propose].
  List<List<ProductDetails>> rounds = [];
  final Map<String, ProductDetails> barcodes = {};
  LookupFailure? failure;
  final excludes = <List<String>>[];
  final saved = <ProductDetails>[];
  int _seq = 0;

  @override
  Future<ProductDetails> byBarcode(String barcode) async {
    final p = barcodes[barcode];
    if (p == null) throw const LookupFailure(LookupFailureKind.notFound);
    return p;
  }

  @override
  Future<List<ProductDetails>> propose(LookupQuery query, {List<ProductDetails> exclude = const []}) async {
    if (failure != null) throw failure!;
    excludes.add([for (final p in exclude) p.describe()]);
    return rounds.isEmpty ? const [] : rounds.removeAt(0);
  }

  @override
  Future<ProductDetails> save(ProductDetails proposal) async {
    final p = ProductDetails(
      id: 'prod${++_seq}',
      name: proposal.name,
      brand: proposal.brand,
      variant: proposal.variant,
      sizeValue: proposal.sizeValue,
      sizeUnit: proposal.sizeUnit,
      barcode: proposal.barcode,
      imageUrl: proposal.imageUrl,
      source: proposal.source,
      sourceUrl: proposal.sourceUrl,
    );
    saved.add(p);
    return p;
  }
}

class FakeVoiceRecorder implements VoiceRecorder {
  bool permission = true;
  bool recording = false;

  @override
  Future<bool> hasPermission() async => permission;
  @override
  Future<void> start() async => recording = true;
  @override
  Future<Uint8List> stop() async {
    recording = false;
    return wavFromPcm16(Uint8List(32000));
  }

  @override
  Future<void> cancel() async => recording = false;
}

class FakeVoiceRepository implements VoiceRepository {
  VoiceResult? result;
  VoiceFailure? failure;
  final engines = <VoiceEngine>[];

  @override
  Future<VoiceResult> parse(Uint8List wav, {required VoiceEngine engine}) async {
    engines.add(engine);
    if (failure != null) throw failure!;
    return result ?? const VoiceResult(transcript: '', items: []);
  }
}

class FakeVerdictFeedback implements VerdictFeedback {
  final played = <Verdict>[];
  @override
  Future<void> play(Verdict verdict) async => played.add(verdict);
}

class FakeScreenAwake implements ScreenAwake {
  bool on = false;
  @override
  Future<void> keepOn(bool value) async => on = value;
}
