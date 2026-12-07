import 'models.dart';

/// Résultat de la lecture d'une saisie rapide comme « 5 كعبات طماطم ».
class ParsedItemText {
  const ParsedItemText({required this.label, required this.quantity, required this.unit, required this.unitGuessed});

  final String label;
  final num quantity;
  final ItemUnit unit;

  /// Vrai quand aucune unité n'a été dite : l'application la signale comme à confirmer.
  final bool unitGuessed;

  @override
  String toString() => 'ParsedItemText($quantity ${unit.name} $label, guessed: $unitGuessed)';
}

/// Mots d'unité en derja, en arabe et en français (F16). Les formes avec article
/// (« الكيلو ») sont gérées par le préfixe « ال ».
const Map<String, ItemUnit> unitWords = {
  // pièce
  'كعبة': ItemUnit.piece, 'كعبات': ItemUnit.piece, 'كعب': ItemUnit.piece,
  'حبة': ItemUnit.piece, 'حبات': ItemUnit.piece, 'حبّة': ItemUnit.piece, 'حبّات': ItemUnit.piece,
  'piece': ItemUnit.piece, 'pièce': ItemUnit.piece, 'pieces': ItemUnit.piece, 'pièces': ItemUnit.piece,
  // kilo
  'كيلو': ItemUnit.kg, 'كيلوات': ItemUnit.kg, 'كيلوهات': ItemUnit.kg, 'كلغ': ItemUnit.kg, 'كغ': ItemUnit.kg,
  'kg': ItemUnit.kg, 'kilo': ItemUnit.kg, 'kilos': ItemUnit.kg,
  // gramme
  'غرام': ItemUnit.g, 'غرامات': ItemUnit.g, 'غ': ItemUnit.g, 'g': ItemUnit.g, 'gr': ItemUnit.g, 'grammes': ItemUnit.g,
  // litre
  'لتر': ItemUnit.l, 'لترات': ItemUnit.l, 'litre': ItemUnit.l, 'litres': ItemUnit.l, 'l': ItemUnit.l,
  // paquet
  'باكو': ItemUnit.pack, 'باكوات': ItemUnit.pack, 'paquet': ItemUnit.pack, 'paquets': ItemUnit.pack,
  'pack': ItemUnit.pack, 'علبة': ItemUnit.pack, 'علب': ItemUnit.pack, 'قرطاس': ItemUnit.pack,
};

/// Quantités dites en mots.
const Map<String, num> _numberWords = {
  'نص': 0.5, 'نصف': 0.5, 'ربع': 0.25,
  'واحد': 1, 'وحدة': 1, 'زوز': 2, 'ثلاثة': 3, 'ثلاثه': 3, 'اربعة': 4, 'أربعة': 4,
  'خمسة': 5, 'ستة': 6, 'سبعة': 7, 'ثمنية': 8, 'تسعة': 9, 'عشرة': 10,
};

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

String _latinDigits(String s) {
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = _arabicDigits.indexOf(ch);
    b.write(i >= 0 ? '$i' : (ch == '٫' || ch == '،' ? '.' : ch));
  }
  return b.toString();
}

ItemUnit? _unitOf(String word) {
  final w = word.toLowerCase();
  return unitWords[w] ?? (w.startsWith('ال') ? unitWords[w.substring(2)] : null);
}

num? _numberOf(String word) {
  final n = num.tryParse(word.replaceAll(',', '.'));
  if (n != null) return n;
  return _numberWords[word];
}

/// Lit « 5 كعبات طماطم », « 2 كيلو بطاطا », « نص كيلو لحم », « زوز باكو حليب »
/// ou « طماطم 3 كيلو ». Sans unité dite : pièce, marquée comme devinée.
ParsedItemText parseItemText(String raw) {
  final words = _latinDigits(raw)
      .trim()
      .replaceAllMapped(RegExp(r'(\d)([^\d\s.,])'), (m) => '${m[1]} ${m[2]}') // « 2kg » → « 2 kg »
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  num? quantity;
  ItemUnit? unit;
  final rest = <String>[];
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    final n = quantity == null ? _numberOf(w) : null;
    if (n != null && n > 0) {
      quantity = n;
      continue;
    }
    final u = unit == null ? _unitOf(w) : null;
    if (u != null && (quantity != null || i + 1 < words.length)) {
      unit = u;
      continue;
    }
    rest.add(w);
  }
  // « كيلو طماطم » : un kilo.
  quantity ??= 1;
  return ParsedItemText(
    label: rest.join(' '),
    quantity: quantity,
    unit: unit ?? ItemUnit.piece,
    unitGuessed: unit == null,
  );
}
