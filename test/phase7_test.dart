import 'dart:async';

import 'package:alqadhiya/features/favorites/domain/favorites.dart';
import 'package:alqadhiya/features/lists/data/offline_lists_repository.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';
import 'shopping_test.dart' show safia15;

const water = ListItem(listId: 'old', label: 'ماء', quantity: 6, categoryId: 'c-other', status: ItemStatus.found,
    product: safia15, criteria: 'باردة');

Future<FakeListsRepository> pastLists() async {
  final lists = FakeListsRepository();
  for (final title in ['قضية 1', 'قضية 2']) {
    final l = await lists.createList('h1', title);
    await lists.saveItem(water.copyWith(listId: l.id), householdId: 'h1');
    await lists.saveItem(ListItem(listId: l.id, label: 'خبز', status: ItemStatus.found), householdId: 'h1');
  }
  await lists.saveItem(
      ListItem(listId: lists.lists.first.id, label: 'حليب', status: ItemStatus.missing), householdId: 'h1');
  await lists.createList('h1', 'قضية جديدة');
  return lists;
}

Future<void> big(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
}

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(find.byKey(Key(key)), 200);
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  test('favoris : les plus achetés d\'abord, sans les manquants ni les retirés', () {
    final bought = [
      water.copyWith(id: 'a'),
      const ListItem(id: 'b', listId: 'x', label: ' خبز ', status: ItemStatus.found),
      water.copyWith(id: 'c'),
      const ListItem(id: 'd', listId: 'y', label: 'خبز', status: ItemStatus.found),
      const ListItem(id: 'e', listId: 'y', label: 'تن', status: ItemStatus.found),
    ];
    final favs = computeFavorites(bought);
    expect([for (final f in favs) (f.item.label.trim(), f.count)], [('ماء', 2), ('خبز', 2), ('تن', 1)]);
    expect(favs.first.item.id, 'a');
    expect(computeFavorites(bought, hidden: {favoriteKey(water)}).map((f) => f.item.label.trim()), ['خبز', 'تن']);
    final copy = copyForList(water, 'new', position: 7);
    expect((copy.id, copy.listId, copy.status, copy.criteria, copy.product.barcode),
        (null, 'new', ItemStatus.pending, 'باردة', safia15.barcode));
  });

  testWidgets('F12 : réajouter un favori en un geste, puis le retirer', (tester) async {
    await big(tester);
    final lists = await pastLists();
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'), lists: lists));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قضية جديدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-favorites')));
    await tester.pumpAndSettle();

    expect(find.text(ar.favoriteTimes(2)), findsNWidgets(2));
    expect(find.text('حليب'), findsNothing);
    await tester.tap(find.byKey(const Key('favAdd-ماء')));
    await tester.pumpAndSettle();
    final added = lists.items.where((i) => i.listId == lists.lists.last.id).single;
    expect((added.label, added.quantity, added.status, added.product.barcode), ('ماء', 6, ItemStatus.pending, safia15.barcode));
    expect(find.text(ar.favoriteAdded('ماء')), findsOneWidget);
    expect(find.text(ar.favoriteInList), findsOneWidget);

    // De droite à gauche : « vers le début » = vers la droite.
    await tester.drag(find.byKey(const Key('fav-خبز')), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fav-خبز')), findsNothing);
    expect((await SharedPreferences.getInstance()).getStringList('hidden_favorites'), ['l:خبز']);
    await tester.tap(find.text(ar.undo));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fav-خبز')), findsOneWidget);
  });

  testWidgets('réglages : prénom, nom du foyer, membres, export', (tester) async {
    await big(tester);
    final account = FakeAccountRepository();
    final sharer = FakeExportSharer();
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'),
        account: account, sharer: sharer));
    await tester.pumpAndSettle();
    await openSettings(tester);
    expect(find.text('${ar.memberYou('Amel')}، Sami'), findsOneWidget);

    await tapKey(tester, 'displayName');
    await tester.enterText(find.byKey(const Key('displayNameField')), 'Amira');
    await tester.tap(find.byKey(const Key('textDialogSave')));
    await tester.pumpAndSettle();
    expect(account.name, 'Amira');
    expect(find.text('Amira'), findsOneWidget);

    await tapKey(tester, 'householdName');
    await tester.enterText(find.byKey(const Key('householdNameField')), 'دارنا');
    await tester.tap(find.byKey(const Key('textDialogSave')));
    await tester.pumpAndSettle();
    expect(account.household, 'دارنا');

    await tapKey(tester, 'exportData');
    expect(sharer.shared.single, ('{"account":{"email":"a@b.tn"}}', ar.exportSubject));
  });

  testWidgets('suppression du compte : deux confirmations, puis téléphone vidé', (tester) async {
    await big(tester);
    final account = FakeAccountRepository();
    final lists = FakeListsRepository();
    final tokens = FakePushTokenStore();
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'),
        account: account, lists: lists, tokens: tokens));
    await tester.pumpAndSettle();
    await openSettings(tester);

    // Première fois : on change d'avis.
    await tapKey(tester, 'deleteAccount');
    expect(find.text(ar.deleteConfirmBodyShared), findsOneWidget);
    await tester.tap(find.text(ar.cancel));
    await tester.pumpAndSettle();
    expect(account.log, isEmpty);

    await tapKey(tester, 'deleteAccount');
    await tester.tap(find.byKey(const Key('deleteConfirm1')));
    await tester.pumpAndSettle();
    expect(find.text(ar.deleteFinalBody), findsOneWidget);
    await tester.tap(find.byKey(const Key('deleteConfirm2')));
    await tester.pumpAndSettle();
    expect(account.log, ['delete']);
    expect(lists.cleared, isTrue);
    expect(find.text(ar.signInTitle), findsOneWidget);
  });

  testWidgets('seul dans le foyer : le message le dit', (tester) async {
    await big(tester);
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'),
        account: FakeAccountRepository()..others = const []));
    await tester.pumpAndSettle();
    await openSettings(tester);
    await tapKey(tester, 'deleteAccount');
    expect(find.text(ar.deleteConfirmBodyAlone), findsOneWidget);
  });

  testWidgets('hors-ligne : bandeau, recherche indisponible, scan sur les produits connus', (tester) async {
    await big(tester);
    final sync = StreamController<SyncState>();
    final lists = FakeListsRepository();
    final l = await lists.createList('h1', 'قضية');
    await lists.saveItem(ListItem(listId: l.id, label: 'ماء', product: safia15), householdId: 'h1');
    final lookup = FakeProductLookupRepository();
    final scans = <String>[];
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'),
        lists: lists, lookup: lookup, scans: scans, sync: sync.stream));
    sync.add(const SyncState(online: false, pending: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offlineBanner')), findsOneWidget);
    expect(find.text('${ar.offlineBanner} · ${ar.offlinePending(3)}'), findsOneWidget);

    await tester.tap(find.text('قضية'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-voice')));
    await tester.pumpAndSettle();
    expect(find.text(ar.offlineUnavailable), findsOneWidget);

    // Scan en rayon d'un code inconnu : verdict tout de suite, sans chercher sur internet.
    await tester.tap(find.byKey(const Key('startShopping')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmStartShopping')));
    await tester.pumpAndSettle();
    scans.add('0000000000000');
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pump();
    expect(find.text(ar.verdictLookingUp), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict-different')), findsOneWidget);
    expect(find.byKey(const Key('verdictPropose')), findsNothing);

    sync.add(const SyncState(online: true, pending: 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offlineBanner')), findsNothing);
  });
}
