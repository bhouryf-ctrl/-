import 'dart:async';
import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:alqadhiya/features/account/data/account_repository.dart';
import 'package:alqadhiya/features/auth/data/auth_repository.dart';
import 'package:alqadhiya/features/households/data/household_repository.dart';
import 'package:alqadhiya/features/lists/data/lists_repository.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/products/data/product_lookup_repository.dart';
import 'package:alqadhiya/features/shopping/application/shopping_providers.dart';
import 'package:alqadhiya/features/shopping/domain/verdict.dart';
import 'package:alqadhiya/features/notifications/data/push_service.dart';
import 'package:alqadhiya/features/notifications/data/push_token_store.dart';
import 'package:alqadhiya/features/substitutions/data/substitutions_repository.dart';
import 'package:alqadhiya/features/substitutions/domain/substitution.dart';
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

  final resetEmails = <String>[];
  final recovery = StreamController<void>.broadcast();
  String? newPassword;
  @override
  Future<void> sendPasswordReset(String email) async => resetEmails.add(email);
  @override
  Stream<void> passwordRecovery() => recovery.stream;
  @override
  Future<void> updatePassword(String password) async => newPassword = password;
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

  int delay = 5;

  @override
  Future<int> substitutionDelay(String householdId) async => delay;

  @override
  Future<void> setSubstitutionDelay(String householdId, int minutes) async => delay = minutes;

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

class FakeListsRepository implements RemoteListsRepository {
  /// Réseau coupé : toute écriture échoue comme sans connexion.
  bool offline = false;
  final pushed = <String>[];
  void _net() {
    if (offline) throw const SocketException('Failed host lookup');
  }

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
  Future<ShoppingList> createList(String householdId, String title, {String? id}) async {
    _net();
    final l = ShoppingList(
      id: id ?? 'l${++_seq}',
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
  Future<void> renameList(String listId, String title) async {
    _net();
    final i = lists.indexWhere((l) => l.id == listId);
    if (i < 0) return;
    final l = lists[i];
    lists[i] = ShoppingList(
        id: l.id, householdId: l.householdId, title: title, status: l.status, updatedAt: DateTime.now(),
        shopperId: l.shopperId);
    _listsCtrl.add(null);
  }

  @override
  Future<void> deleteList(String listId) async {
    _net();
    lists.removeWhere((l) => l.id == listId);
    items.removeWhere((i) => i.listId == listId);
    _listsCtrl.add(null);
    _itemsCtrl.add(null);
  }

  @override
  Stream<List<ListItem>> watchItems(String listId) async* {
    yield items.where((i) => i.listId == listId).toList();
    await for (final _ in _itemsCtrl.stream) {
      yield items.where((i) => i.listId == listId).toList();
    }
  }

  @override
  Stream<List<ListItem>> watchHouseholdItems() async* {
    yield List.of(items);
    await for (final _ in _itemsCtrl.stream) {
      yield List.of(items);
    }
  }

  /// Dernier moment de modification connu par article (la dernière modification gagne).
  final changedAt = <String, DateTime>{};

  bool _stale(String id, DateTime? at) {
    final known = changedAt[id];
    if (at == null) return false;
    if (known != null && at.isBefore(known)) return true;
    changedAt[id] = at;
    return false;
  }

  @override
  Future<void> pushItem(ListItem item, {required String householdId, required bool isNew, DateTime? changedAt}) async {
    _net();
    pushed.add('save ${item.label}');
    if (_stale(item.id!, changedAt)) return;
    final existing = items.where((i) => i.id == item.id).firstOrNull;
    await saveItem(existing == null ? item : item.copyWith(status: existing.status), householdId: householdId);
  }

  @override
  Future<void> saveItem(ListItem item, {required String householdId}) async {
    _net();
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
    _net();
    pushed.add('delete $itemId');
    items.removeWhere((i) => i.id == itemId);
    _itemsCtrl.add(null);
  }

  final scans = <(String, String, String)>[];

  @override
  Future<void> setItemStatus(String itemId, ItemStatus status, {DateTime? changedAt}) async {
    _net();
    pushed.add('status ${status.name}');
    if (_stale(itemId, changedAt)) return;
    final i = items.indexWhere((x) => x.id == itemId);
    items[i] = items[i].withStatus(status);
    _itemsCtrl.add(null);
  }

  @override
  Future<void> setListStatus(String listId, ListStatus status, {String? shopperId}) async {
    _net();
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
  Future<void> recordScan({required String itemId, required String barcode, required String verdict, String? id}) async {
    _net();
    scans.add((itemId, barcode, verdict));
  }

  @override
  Future<List<ListItem>> boughtItems(String householdId) async {
    final order = [
      for (final l in lists.where((l) => l.householdId == householdId).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)))
        l.id,
    ];
    return items
        .where((i) => order.contains(i.listId) && (i.status == ItemStatus.found || i.status == ItemStatus.substituted))
        .toList()
      ..sort((a, b) => order.indexOf(a.listId).compareTo(order.indexOf(b.listId)));
  }

  @override
  Future<ProductDetails?> productByBarcode(String barcode) async =>
      items.where((i) => i.product.barcode == barcode).firstOrNull?.product;

  bool cleared = false;
  @override
  Future<void> clearLocal() async => cleared = true;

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
  final langs = <String>[];

  @override
  Future<VoiceResult> parse(Uint8List wav, {required VoiceEngine engine, String lang = 'ar'}) async {
    engines.add(engine);
    langs.add(lang);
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

/// Imite le serveur : échéance selon le délai du foyer, décision qui met l'article à jour.
class FakeSubstitutionsRepository implements SubstitutionsRepository {
  FakeSubstitutionsRepository(this.lists, {this.delayMinutes = 5});
  final FakeListsRepository lists;
  final int delayMinutes;
  final subs = <Substitution>[];
  final _ctrl = StreamController<void>.broadcast();
  int _seq = 0;

  @override
  Stream<List<Substitution>> watchForList(String listId) async* {
    List<Substitution> mine() => subs.where((s) => s.listId == listId).toList();
    yield mine();
    await for (final _ in _ctrl.stream) {
      yield mine();
    }
  }

  @override
  Future<void> propose(SubstitutionProposal p) async {
    if (subs.any((s) => s.itemId == p.itemId && s.isPending)) {
      throw const SubstitutionFailure(SubstitutionFailureKind.alreadyPending);
    }
    final item = lists.items.firstWhere((i) => i.id == p.itemId);
    final now = DateTime.now();
    subs.add(Substitution(
      id: 's${++_seq}',
      itemId: p.itemId,
      listId: item.listId,
      productId: p.productId,
      label: p.label,
      brand: p.brand,
      photo: p.photo,
      status: SubstitutionStatus.pending,
      createdAt: now,
      expiresAt: now.add(Duration(minutes: delayMinutes)),
    ));
    _ctrl.add(null);
  }

  void _set(String id, SubstitutionStatus status) {
    final i = subs.indexWhere((s) => s.id == id);
    final s = subs[i];
    subs[i] = Substitution(
      id: s.id, itemId: s.itemId, listId: s.listId, productId: s.productId, label: s.label, brand: s.brand,
      photo: s.photo, status: status, createdAt: s.createdAt, expiresAt: s.expiresAt, decidedAt: DateTime.now(),
    );
    _ctrl.add(null);
  }

  @override
  Future<void> decide(String substitutionId, {required bool accept}) async {
    final s = subs.firstWhere((x) => x.id == substitutionId);
    if (!s.isPending) throw const SubstitutionFailure(SubstitutionFailureKind.alreadyDecided);
    _set(substitutionId, accept ? SubstitutionStatus.accepted : SubstitutionStatus.refused);
    await lists.setItemStatus(s.itemId, accept ? ItemStatus.substituted : ItemStatus.pending);
  }

  /// La règle « كيف ما تشوف » passe à l'échéance (fait par pg_cron sur le serveur).
  Future<void> autoApply(String substitutionId) async {
    final s = subs.firstWhere((x) => x.id == substitutionId);
    _set(substitutionId, SubstitutionStatus.autoApplied);
    await lists.setItemStatus(s.itemId, ItemStatus.substituted);
  }
}

class FakePushService implements PushService {
  FakePushService({this.permission = PushPermission.granted, this.initialNotice});
  PushPermission permission;
  PushNotice? initialNotice;
  String deviceToken = 'tok-1';
  int permissionRequests = 0;
  bool deleted = false;
  final foregroundCtrl = StreamController<PushNotice>.broadcast();
  final openedCtrl = StreamController<PushNotice>.broadcast();
  final refreshCtrl = StreamController<String>.broadcast();

  @override
  bool get available => true;
  @override
  Future<PushPermission> requestPermission() async {
    permissionRequests++;
    return permission;
  }

  @override
  Future<String?> token() async => deviceToken;
  @override
  Stream<String> get tokenRefresh => refreshCtrl.stream;
  @override
  Stream<PushNotice> get foreground => foregroundCtrl.stream;
  @override
  Stream<PushNotice> get opened => openedCtrl.stream;
  @override
  Future<PushNotice?> initial() async => initialNotice;
  @override
  Future<void> deleteToken() async => deleted = true;
}

class FakePushTokenStore implements PushTokenStore {
  final saved = <String?>[];
  String? get current => saved.isEmpty ? null : saved.last;
  @override
  Future<void> save(String? token) async => saved.add(token);
}

class FakeAccountRepository implements AccountRepository {
  String? name = 'Amel';
  String household = 'دار عمل';
  List<Member> others = const [Member(id: 'u2', name: 'Sami')];
  final log = <String>[];

  @override
  Future<String?> displayName() async => name;
  @override
  Future<void> setDisplayName(String n) async => name = n;
  @override
  Future<List<Member>> members(String householdId) async => [Member(id: 'u1', name: name), ...others];
  @override
  Future<String?> householdName(String householdId) async => household;
  @override
  Future<void> renameHousehold(String householdId, String n) async => household = n;
  @override
  Future<String> exportJson() async {
    log.add('export');
    return '{"account":{"email":"a@b.tn"}}';
  }

  @override
  Future<void> deleteAccount() async => log.add('delete');
}

class FakeExportSharer implements ExportSharer {
  final shared = <(String, String)>[];
  @override
  Future<void> share(String json, {required String subject}) async => shared.add((json, subject));
}
