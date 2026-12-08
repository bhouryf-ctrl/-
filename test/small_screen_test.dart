import 'package:alqadhiya/core/l10n/app_language.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show appWith, signedIn;
import 'fakes.dart';

void main() {
  for (final language in AppLanguage.values) {
    testWidgets('petit écran, texte x1.5 : pas de débordement (${language.name})', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final lists = FakeListsRepository();
      final l = await lists.createList('h1', 'قضية السبت متاع الجمعة الطويلة');
      for (final n in ['ماء معدني صافية', 'طماطم حمراء', 'حليب']) {
        await lists.saveItem(
          ListItem(
            listId: l.id,
            label: n,
            categoryId: 'c-other',
            quantity: 2,
            unit: ItemUnit.kg,
            criteria: 'حمراء وصحاح وما فيهاش ضربات',
          ),
          householdId: 'h1',
        );
      }
      await tester.pumpWidget(
        appWith(
          auth: FakeAuthRepository(user: signedIn),
          households: FakeHouseholdRepository(householdId: 'h1'),
          lists: lists,
          language: language,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('قضية السبت متاع الجمعة الطويلة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حليب'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('startShopping')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmStartShopping')));
      await tester.pumpAndSettle();
      for (final i in lists.items) {
        await tester.tap(find.byKey(Key('check-${i.id}')));
        await tester.pumpAndSettle();
      }
      await tester.scrollUntilVisible(find.byKey(const Key('allDone')), 200);
    });
  }
}
