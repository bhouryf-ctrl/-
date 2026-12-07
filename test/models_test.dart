import 'package:alqadhiya/features/households/data/household_repository.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/lists/presentation/item_sheet_screen.dart';
import 'package:alqadhiya/features/lists/presentation/labels.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('parseInvitationCode', () {
    test('accepte un code, un lien ou un code mal tapé', () {
      expect(parseInvitationCode('ABCD2345'), 'ABCD2345');
      expect(parseInvitationCode(' abcd-2345 '), 'ABCD2345');
      expect(parseInvitationCode('tn.alqadhiya.app://join?code=abcd2345'), 'ABCD2345');
    });
    test('refuse le reste', () {
      expect(parseInvitationCode('ABC'), isNull);
      expect(parseInvitationCode('https://example.com/?code=ABCD2345X'), isNull);
    });
    test('le lien d’invitation est lisible par le parseur', () {
      final inv = Invitation(code: 'XYZW2345', expiresAt: DateTime.now());
      expect(parseInvitationCode(inv.link.toString()), 'XYZW2345');
    });
  });

  test('ListItem : aller-retour base de données', () {
    final row = {
      'id': 'i1', 'list_id': 'l1', 'label': 'طماطم', 'category_id': 'c-leg',
      'quantity': '1.5', 'unit': 'kg', 'criteria': 'حمراء', 'note': null,
      'photo_url': null, 'max_price': 3, 'substitution_rule': 'same_brand',
      'status': 'pending', 'position': 2, 'product_id': 'p1',
    };
    final item = ListItem.fromRow(row);
    expect(item.quantity, 1.5);
    expect(item.unit, ItemUnit.kg);
    expect(item.substitutionRule, SubstitutionRule.sameBrand);
    final back = item.toRow(productId: 'p1');
    expect(back['unit'], 'kg');
    expect(back['substitution_rule'], 'same_brand');
    expect(back['note'], isNull);
  });

  test('groupByCategory : ordre des catégories, inconnues à la fin', () {
    final items = [
      const ListItem(listId: 'l', label: 'طماطم', categoryId: 'c-leg'),
      const ListItem(listId: 'l', label: 'تفاح', categoryId: 'c-fruit'),
      const ListItem(listId: 'l', label: '؟', categoryId: 'inconnue'),
    ];
    final g = groupByCategory(items, testCategories);
    expect(g.map((e) => e.$1?.slug).toList(), ['fruits', 'legumes', null]);
  });

  test('saisie des nombres', () {
    expect(parseDecimal('1,5'), 1.5);
    expect(parseDecimal(''), isNull);
    expect(formatQuantity(5.0), '5');
    expect(formatQuantity(1.50), '1.5');
  });
}
