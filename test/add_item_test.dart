import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/products/data/product_lookup_repository.dart';
import 'package:alqadhiya/features/products/presentation/barcode_scan_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';

const cornflakes = ProductDetails(
  name: 'Corn Flakes',
  brand: "Kellogg's",
  sizeValue: 375,
  sizeUnit: 'g',
  imageUrl: 'https://images.example.invalid/cf.jpg',
  source: 'web',
);
const nestle = ProductDetails(name: 'Corn Flakes', brand: 'Nestlé', sizeValue: 500, sizeUnit: 'g', source: 'web');
const delice = ProductDetails(name: 'Lait demi-écrémé', brand: 'Délice', sizeValue: 1, sizeUnit: 'l', source: 'off');

Future<(FakeListsRepository, FakeProductLookupRepository)> openList(
  WidgetTester tester, {
  FakeProductLookupRepository? lookup,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final lists = FakeListsRepository();
  await lists.createList('h1', 'قضية السبت');
  final fakeLookup = lookup ?? FakeProductLookupRepository();
  await tester.pumpWidget(appWith(
    auth: FakeAuthRepository(user: signedIn),
    households: FakeHouseholdRepository(householdId: 'h1'),
    lists: lists,
    lookup: fakeLookup,
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('قضية السبت'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('addItem')));
  await tester.pumpAndSettle();
  return (lists, fakeLookup);
}

void main() {
  testWidgets('F16 : saisie rapide « 5 كعبات طماطم » ajoute 5 pièces', (tester) async {
    final (lists, _) = await openList(tester);
    await tester.enterText(find.byKey(const Key('quickAddField')), '5 كعبات طماطم');
    await tester.pump();
    await tester.tap(find.byKey(const Key('quickAddButton')));
    await tester.pumpAndSettle();

    final item = lists.items.single;
    expect((item.label, item.quantity, item.unit, item.categoryId), ('طماطم', 5, ItemUnit.piece, 'c-leg'));
    // Le rayon est deviné (طماطم → خضرة) au lieu de « حاجات أخرى ».
    expect(find.text(ar.quickAdded('طماطم')), findsOneWidget);

    // La feuille reste ouverte pour enchaîner ; « 2 كيلو بطاطا » donne 2 kg.
    await tester.enterText(find.byKey(const Key('quickAddField')), '2 كيلو بطاطا');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(lists.items.last.unit, ItemUnit.kg);
    expect(lists.items.last.quantity, 2);
  });

  testWidgets('F05 : nom → propositions, « autres », choix → fiche pré-remplie', (tester) async {
    final lookup = FakeProductLookupRepository()
      ..rounds = [
        [cornflakes],
        [nestle, cornflakes.copyWith(brand: 'Lilas')],
      ];
    final (lists, _) = await openList(tester, lookup: lookup);
    await tester.enterText(find.byKey(const Key('quickAddField')), '2 cornflakes');
    await tester.pump();
    await tester.tap(find.byKey(const Key('add-name')));
    await tester.pumpAndSettle();

    expect(find.text(ar.proposalsTitle), findsOneWidget);
    expect(find.text("Kellogg's · 375 g"), findsOneWidget);

    await tester.tap(find.byKey(const Key('proposalsMore')));
    await tester.pumpAndSettle();
    expect(lookup.excludes.last, ["Kellogg's Corn Flakes 375 g"]);
    expect(find.text('Nestlé · 500 g'), findsOneWidget);

    await tester.tap(find.byKey(Key('pick-${nestle.describe()}')));
    await tester.pumpAndSettle();

    // Fiche pré-remplie : produit, quantité dite, unité à confirmer.
    expect(find.byKey(const Key('productHeader')), findsOneWidget);
    expect(find.text(ar.productSourceWeb), findsOneWidget);
    expect(find.text(ar.unitToConfirm), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Corn Flakes'), findsOneWidget);

    await tester.tap(find.byKey(const Key('saveItem')));
    await tester.pumpAndSettle();
    final item = lists.items.single;
    expect(item.quantity, 2);
    expect(item.product.id, 'prod1');
    expect(item.product.source, 'web');
    expect(lookup.saved.single.brand, 'Nestlé');
  });

  testWidgets('fiche trouvée puis modifiée : copie manuelle, photo gardée', (tester) async {
    final lookup = FakeProductLookupRepository()..rounds = [[delice]];
    final (lists, _) = await openList(tester, lookup: lookup);
    await tester.enterText(find.byKey(const Key('quickAddField')), 'حليب');
    await tester.pump();
    await tester.tap(find.byKey(const Key('add-name')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('pick-${delice.describe()}')));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, ar.itemSize), '0,5');
    await tester.tap(find.byKey(const Key('saveItem')));
    await tester.pumpAndSettle();

    final p = lists.items.single.product;
    expect(p.id, isNull);
    expect(p.source, 'manual');
    expect(p.sizeValue, 0.5);
    expect(p.brand, 'Délice');
  });

  testWidgets('lien illisible : message clair et saisie manuelle possible', (tester) async {
    final lookup = FakeProductLookupRepository()..failure = const LookupFailure(LookupFailureKind.badLink);
    await openList(tester, lookup: lookup);
    await tester.tap(find.byKey(const Key('add-link')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('linkField')), 'pas un lien');
    await tester.tap(find.byKey(const Key('linkSearch')));
    await tester.pumpAndSettle();
    expect(find.text(ar.linkInvalid), findsOneWidget);

    await tester.enterText(find.byKey(const Key('linkField')), 'https://shop.example.tn/p/1');
    await tester.tap(find.byKey(const Key('linkSearch')));
    await tester.pumpAndSettle();
    expect(find.text(ar.lookupBadLink), findsOneWidget);

    await tester.tap(find.byKey(const Key('proposalsManual')));
    await tester.pumpAndSettle();
    expect(find.text(ar.itemSheetNew), findsOneWidget);
  });

  test('parseProductBarcode', () {
    expect(parseProductBarcode('6194002410107'), '6194002410107');
    expect(parseProductBarcode('12345'), isNull);
    expect(parseProductBarcode(null), isNull);
  });

  test('describe() suit le format du serveur', () {
    expect(const ProductDetails(brand: 'Safia', name: 'Eau', sizeValue: 1.5, sizeUnit: 'l').describe(), 'Safia Eau 1.5 l');
    expect(cornflakes.describe(), "Kellogg's Corn Flakes 375 g");
  });
}
