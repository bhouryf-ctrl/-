import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/shopping/domain/verdict.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';

const safia15 = ProductDetails(
    id: 'p-safia', brand: 'Safia', name: 'Eau minérale naturelle', sizeValue: 1.5, sizeUnit: 'l',
    barcode: '6194002410107', source: 'off');
const safia05 = ProductDetails(
    brand: 'Safia', name: 'Eau minérale naturelle', sizeValue: 0.5, sizeUnit: 'l', barcode: '6194002410060', source: 'off');

class Ctx {
  Ctx(this.lists, this.feedback, this.awake, this.scans, this.lookup);
  final FakeListsRepository lists;
  final FakeVerdictFeedback feedback;
  final FakeScreenAwake awake;
  final List<String> scans;
  final FakeProductLookupRepository lookup;
  ListItem item(String label) => lists.items.firstWhere((i) => i.label == label);
}

/// Liste avec une eau Safia (code-barres) et des tomates sans code-barres, ouverte en mode courses.
Future<Ctx> startShopping(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final lists = FakeListsRepository();
  final l = await lists.createList('h1', 'قضية السبت');
  await lists.saveItem(
      ListItem(listId: l.id, label: 'ماء', categoryId: 'c-other', quantity: 6, unit: ItemUnit.piece, product: safia15),
      householdId: 'h1');
  await lists.saveItem(
      ListItem(listId: l.id, label: 'طماطم', categoryId: 'c-leg', quantity: 2, unit: ItemUnit.kg, criteria: 'حمراء وصحاح'),
      householdId: 'h1');
  final ctx = Ctx(lists, FakeVerdictFeedback(), FakeScreenAwake(), <String>[],
      FakeProductLookupRepository()..barcodes[safia05.barcode!] = safia05);
  await tester.pumpWidget(appWith(
    auth: FakeAuthRepository(user: signedIn),
    households: FakeHouseholdRepository(householdId: 'h1'),
    lists: lists,
    lookup: ctx.lookup,
    scans: ctx.scans,
    feedback: ctx.feedback,
    awake: ctx.awake,
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('قضية السبت'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('startShopping')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('confirmStartShopping')));
  await tester.pumpAndSettle();
  return ctx;
}

void main() {
  testWidgets('F11 : mode courses, compteur, écran allumé, statut de la liste', (tester) async {
    final c = await startShopping(tester);
    expect(find.text(ar.shoppingTitle), findsOneWidget);
    expect(find.text(ar.shoppingRemaining(2)), findsOneWidget);
    expect(c.awake.on, isTrue);
    expect((c.lists.lists.single.status, c.lists.lists.single.shopperId), (ListStatus.shopping, 'u1'));
    // Unité en gros (F16).
    expect(find.text(ar.unitKg), findsOneWidget);

    // Coche à la main, puis décoche.
    await tester.tap(find.byKey(Key('check-${c.item('طماطم').id}')));
    await tester.pumpAndSettle();
    expect(c.item('طماطم').status, ItemStatus.found);
    expect(find.text(ar.shoppingRemaining(1)), findsOneWidget);
    await tester.tap(find.byKey(Key('check-${c.item('طماطم').id}')));
    await tester.pumpAndSettle();
    expect(c.item('طماطم').status, ItemStatus.pending);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(c.awake.on, isFalse);
    expect(find.text(ar.shoppingOpen), findsOneWidget);
  });

  testWidgets('F06 : bon produit → vert, son et vibration, dans la قفة', (tester) async {
    final c = await startShopping(tester);
    c.scans.add(safia15.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('verdict-match')), findsOneWidget);
    expect(find.text(ar.verdictMatchTitle), findsOneWidget);
    expect(c.feedback.played, [Verdict.match]);
    expect(c.lists.scans.single, (c.item('ماء').id, safia15.barcode, 'match'));

    await tester.tap(find.byKey(const Key('verdictPutInBasket')));
    await tester.pumpAndSettle();
    expect(c.item('ماء').status, ItemStatus.found);
    expect(find.text(ar.shoppingRemaining(1)), findsOneWidget);
  });

  testWidgets('F06 : autre format → orange ; on rescanne le bon → vert', (tester) async {
    final c = await startShopping(tester);
    c.scans.addAll([safia05.barcode!, safia15.barcode!]);
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict-close')), findsOneWidget);
    expect(find.text(ar.verdictCloseBody), findsOneWidget);
    expect(find.text(ar.verdictExpected('ماء')), findsOneWidget);

    await tester.tap(find.byKey(const Key('verdictRescan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict-match')), findsOneWidget);
    expect(c.feedback.played, [Verdict.close, Verdict.match]);
  });

  testWidgets('F06 : produit inconnu → rouge, pas dans la liste', (tester) async {
    final c = await startShopping(tester);
    c.scans.add('0000000000000');
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict-different')), findsOneWidget);
    expect(find.text(ar.verdictNotInList), findsOneWidget);
    expect(c.lists.scans, isEmpty);
    await tester.tap(find.byKey(const Key('verdictBack')));
    await tester.pumpAndSettle();
    expect(find.text(ar.shoppingTitle), findsOneWidget);
  });

  testWidgets('scan depuis la fiche d’un article : verdict pour cet article', (tester) async {
    final c = await startShopping(tester);
    c.scans.add(safia05.barcode!);
    await tester.tap(find.text('ماء'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detailScan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict-close')), findsOneWidget);
    expect(c.lists.scans.single.$3, 'close');
  });

  testWidgets('F07 : sans code-barres, critères visibles et marqué manquant', (tester) async {
    final c = await startShopping(tester);
    await tester.tap(find.text('طماطم'));
    await tester.pumpAndSettle();
    expect(find.text('حمراء وصحاح'), findsWidgets);
    expect(find.byKey(const Key('detailScan')), findsNothing);
    await tester.tap(find.byKey(const Key('detailMissing')));
    await tester.pumpAndSettle();
    expect(c.item('طماطم').status, ItemStatus.missing);
    expect(find.text(ar.itemStatusMissing), findsOneWidget);
  });

  testWidgets('fin des courses : confirmation, récapitulatif, liste terminée', (tester) async {
    final c = await startShopping(tester);
    await tester.tap(find.byKey(Key('check-${c.item('ماء').id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('finishShopping')));
    await tester.pumpAndSettle();
    expect(find.text(ar.shoppingFinishConfirmBody(1)), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmFinish')));
    await tester.pumpAndSettle();

    expect(find.text(ar.recapTitle), findsOneWidget);
    expect(c.lists.lists.single.status, ListStatus.done);
    expect(tester.widget<Text>(find.byKey(const Key('recap-found'))).data, '1');
    // Ce qui n'a pas été coché passe en « manquant » : rien ne reste en suspens.
    expect(tester.widget<Text>(find.byKey(const Key('recap-missing'))).data, '1');
    expect(c.item('طماطم').status, ItemStatus.missing);

    await tester.tap(find.byKey(const Key('recapBack')));
    await tester.pumpAndSettle();
    expect(find.text(ar.listsTitle), findsOneWidget);
  });
}
