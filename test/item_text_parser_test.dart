import 'package:alqadhiya/features/lists/domain/item_text_parser.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void expectParsed(String input, String label, num quantity, ItemUnit unit, {bool guessed = false}) {
    final p = parseItemText(input);
    expect((p.label, p.quantity, p.unit, p.unitGuessed), (label, quantity, unit, guessed), reason: input);
  }

  test('F16 : « 5 كعبات طماطم » donne 5 pièces', () {
    expectParsed('5 كعبات طماطم', 'طماطم', 5, ItemUnit.piece);
  });

  test('kilos, grammes, litres, paquets', () {
    expectParsed('2 كيلو بطاطا', 'بطاطا', 2, ItemUnit.kg);
    expectParsed('نص كيلو لحم', 'لحم', 0.5, ItemUnit.kg);
    expectParsed('500 غرام جبن', 'جبن', 500, ItemUnit.g);
    expectParsed('زوز باكو حليب', 'حليب', 2, ItemUnit.pack);
    expectParsed('1,5 لتر زيت', 'زيت', 1.5, ItemUnit.l);
    expectParsed('طماطم 3 كيلو', 'طماطم', 3, ItemUnit.kg);
    expectParsed('2kg sucre', 'sucre', 2, ItemUnit.kg);
    expectParsed('كيلو بصل', 'بصل', 1, ItemUnit.kg);
    expectParsed('3 الكيلو موز', 'موز', 3, ItemUnit.kg);
  });

  test('chiffres arabes', () {
    expectParsed('٥ حبات بيض', 'بيض', 5, ItemUnit.piece);
  });

  test('unité non dite : pièce devinée', () {
    expectParsed('3 خبز', 'خبز', 3, ItemUnit.piece, guessed: true);
    expectParsed('cornflakes', 'cornflakes', 1, ItemUnit.piece, guessed: true);
  });

  test('un mot d’unité seul reste le nom', () {
    expectParsed('باكو', 'باكو', 1, ItemUnit.piece, guessed: true);
  });
}
