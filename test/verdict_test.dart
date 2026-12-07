import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/shopping/domain/verdict.dart';
import 'package:flutter_test/flutter_test.dart';

ListItem item(String id, ProductDetails p, {ItemStatus status = ItemStatus.pending}) =>
    ListItem(id: id, listId: 'l', label: p.name ?? id, product: p, status: status);

const safia15 = ProductDetails(brand: 'Safia', name: 'Eau minérale naturelle', sizeValue: 1.5, sizeUnit: 'l', barcode: '6194002410107');
const safia05 = ProductDetails(brand: 'SAFIA', name: 'Eau minérale naturelle 0,5 L', sizeValue: 0.5, sizeUnit: 'l', barcode: '6194002410060');
const majorChoco = ProductDetails(brand: 'Major', name: 'Biscuit chocolat', barcode: '6191111111111');
const majorFraise = ProductDetails(brand: 'Major', name: 'Gaufrette fraise', barcode: '6192222222222');
const delice = ProductDetails(brand: 'Délice', name: 'Lait demi-écrémé', barcode: '6193333333333');

void main() {
  test('match : même code-barres, même sans fiche du produit scanné', () {
    expect(verdictFor(item('a', safia15), '6194002410107', null), Verdict.match);
  });

  test('close : même marque, même gamme, autre format', () {
    expect(verdictFor(item('a', safia15), safia05.barcode!, safia05), Verdict.close);
  });

  test('different : même marque mais autre gamme, ou autre marque, ou produit inconnu', () {
    expect(verdictFor(item('a', majorChoco), majorFraise.barcode!, majorFraise), Verdict.different);
    expect(verdictFor(item('a', safia15), delice.barcode!, delice), Verdict.different);
    expect(verdictFor(item('a', safia15), '0000000000000', null), Verdict.different);
  });

  test('article sans code-barres ni marque : jamais match ni close', () {
    expect(verdictFor(item('a', const ProductDetails(name: 'طماطم')), safia15.barcode!, safia15), Verdict.different);
  });

  test('scan sur toute la liste : article exact, sinon proche, en privilégiant les restants', () {
    final items = [
      item('done', safia15, status: ItemStatus.found),
      item('lait', delice),
      item('eau', safia15),
    ];
    final exact = verdictForList(items, safia15.barcode!, safia15);
    expect((exact.verdict, exact.item?.id), (Verdict.match, 'eau'));

    final close = verdictForList(items, safia05.barcode!, safia05);
    expect((close.verdict, close.item?.id), (Verdict.close, 'eau'));

    final none = verdictForList(items, majorFraise.barcode!, majorFraise);
    expect((none.verdict, none.item), (Verdict.different, null));
  });
}
