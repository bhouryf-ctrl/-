import 'package:alqadhiya/features/lists/domain/category_guess.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';

/// Améliorations d'ergonomie : annuler, renommer, mot de passe oublié, fiche non enregistrée.
Future<FakeListsRepository> openApp(WidgetTester tester, {FakeAuthRepository? auth}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final lists = FakeListsRepository();
  final l = await lists.createList('h1', 'قضية السبت');
  await lists.saveItem(
    ListItem(listId: l.id, label: 'حليب', categoryId: 'c-other', quantity: 2, unit: ItemUnit.piece),
    householdId: 'h1',
  );
  await tester.pumpWidget(
    appWith(
      auth: auth ?? FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
    ),
  );
  await tester.pumpAndSettle();
  return lists;
}

void main() {
  test('rayon deviné depuis le mot', () {
    expect(guessCategorySlug('طماطم'), 'legumes');
    expect(guessCategorySlug('2 كيلو بطاطا'), 'legumes');
    expect(guessCategorySlug('الحليب'), 'cremerie');
    expect(guessCategorySlug('حليب صغار'), 'bebe'); // le plus long gagne
    expect(guessCategorySlug('huile'), 'epicerie');
    expect(guessCategorySlug('مسمار'), isNull);
  });

  testWidgets('supprimer un article puis « رجّع »', (tester) async {
    final lists = await openApp(tester);
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('حليب'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(lists.items, isEmpty);
    await tester.tap(find.text(ar.undo));
    await tester.pumpAndSettle();
    expect(lists.items.single.label, 'حليب');
    expect(lists.items.single.quantity, 2);
  });

  testWidgets('renommer puis supprimer une liste', (tester) async {
    final lists = await openApp(tester);
    final id = lists.lists.single.id;
    await tester.tap(find.byKey(Key('listMenu_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('renameList')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('listTitle')), 'قضية الأحد');
    await tester.tap(find.byKey(const Key('createList')));
    await tester.pumpAndSettle();
    expect(lists.lists.single.title, 'قضية الأحد');
    expect(find.text('قضية الأحد'), findsOneWidget);

    await tester.longPress(find.text('قضية الأحد'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteList')));
    await tester.pumpAndSettle();
    expect(find.text(ar.listDeleteConfirmTitle('قضية الأحد')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmDeleteList')));
    await tester.pumpAndSettle();
    expect(lists.lists, isEmpty);
    expect(find.text(ar.listsEmpty), findsOneWidget);
  });

  testWidgets('supprimer la liste depuis la liste ouverte', (tester) async {
    final lists = await openApp(tester);
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('listScreenMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteList')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteList')));
    await tester.pumpAndSettle();
    expect(lists.lists, isEmpty);
    expect(find.text(ar.listsEmpty), findsOneWidget);
  });

  testWidgets('fiche modifiée : on demande avant de partir sans enregistrer', (tester) async {
    final lists = await openApp(tester);
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حليب'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quantityMore')));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(ar.unsavedTitle), findsOneWidget);
    await tester.tap(find.text(ar.save).last);
    await tester.pumpAndSettle();
    expect(lists.items.single.quantity, 3);
    expect(find.text(ar.itemSheetEdit), findsNothing);
  });

  testWidgets('mot de passe oublié puis nouveau mot de passe', (tester) async {
    final auth = FakeAuthRepository();
    await tester.pumpWidget(appWith(auth: auth));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('forgotPassword')));
    await tester.pumpAndSettle();
    expect(find.text(ar.forgotPasswordNeedEmail), findsOneWidget);
    expect(auth.resetEmails, isEmpty);

    await tester.enterText(find.byKey(const Key('email')), 'a@b.tn');
    await tester.tap(find.byKey(const Key('forgotPassword')));
    await tester.pumpAndSettle();
    expect(auth.resetEmails, ['a@b.tn']);
    expect(find.text(ar.forgotPasswordSent), findsOneWidget);
  });
}
