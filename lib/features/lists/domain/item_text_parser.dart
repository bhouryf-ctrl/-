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

/// Mots d'unité en derja, en arabe, en français et en anglais (F16). Les formes avec article
/// (« الكيلو ») sont gérées par le préfixe « ال ».
const Map<String, ItemUnit> unitWords = {
  // pièce
  'كعبة': ItemUnit.piece, 'كعبات': ItemUnit.piece, 'كعب': ItemUnit.piece,
  'حبة': ItemUnit.piece, 'حبات': ItemUnit.piece, 'حبّة': ItemUnit.piece, 'حبّات': ItemUnit.piece,
  'piece': ItemUnit.piece, 'pièce': ItemUnit.piece, 'pieces': ItemUnit.piece, 'pièces': ItemUnit.piece,
  'pc': ItemUnit.piece, 'pcs': ItemUnit.piece, 'pce': ItemUnit.piece, 'pces': ItemUnit.piece,
  // kilo
  'كيلو': ItemUnit.kg, 'كيلوات': ItemUnit.kg, 'كيلوهات': ItemUnit.kg, 'كلغ': ItemUnit.kg, 'كغ': ItemUnit.kg,
  'kg': ItemUnit.kg, 'kilo': ItemUnit.kg, 'kilos': ItemUnit.kg, 'kilogramme': ItemUnit.kg, 'kilogrammes': ItemUnit.kg,
  'kilogram': ItemUnit.kg, 'kilograms': ItemUnit.kg,
  // gramme
  'غرام': ItemUnit.g, 'غرامات': ItemUnit.g, 'غ': ItemUnit.g, 'g': ItemUnit.g, 'gr': ItemUnit.g, 'grammes': ItemUnit.g,
  'gramme': ItemUnit.g, 'gram': ItemUnit.g, 'grams': ItemUnit.g,
  // litre
  'لتر': ItemUnit.l, 'لترات': ItemUnit.l, 'litre': ItemUnit.l, 'litres': ItemUnit.l, 'l': ItemUnit.l,
  'liter': ItemUnit.l, 'liters': ItemUnit.l,
  // paquet
  'باكو': ItemUnit.pack, 'باكوات': ItemUnit.pack, 'paquet': ItemUnit.pack, 'paquets': ItemUnit.pack,
  'pack': ItemUnit.pack, 'علبة': ItemUnit.pack, 'علب': ItemUnit.pack, 'قرطاس': ItemUnit.pack,
  'packs': ItemUnit.pack, 'boîte': ItemUnit.pack, 'boîtes': ItemUnit.pack, 'boite': ItemUnit.pack, 'boites': ItemUnit.pack,
  'box': ItemUnit.pack, 'boxes': ItemUnit.pack, 'packet': ItemUnit.pack, 'packets': ItemUnit.pack,
};

/// Quantités dites en mots.
const Map<String, num> _numberWords = {
  'نص': 0.5, 'نصف': 0.5, 'ربع': 0.25,
  'واحد': 1, 'وحدة': 1, 'زوز': 2, 'ثلاثة': 3, 'ثلاثه': 3, 'اربعة': 4, 'أربعة': 4,
  'خمسة': 5, 'ستة': 6, 'سبعة': 7, 'ثمنية': 8, 'تسعة': 9, 'عشرة': 10,
  // français
  'demi': 0.5, 'un': 1, 'une': 1, 'deux': 2, 'trois': 3, 'quatre': 4, 'cinq': 5, 'six': 6, 'sept': 7, 'huit': 8,
  'neuf': 9, 'dix': 10, 'douze': 12,
  // anglais
  'half': 0.5, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
  'dozen': 12,
};

/// « 2 kg de tomates », « 500 g d'huile », « 2 kg of rice » : le petit mot de liaison ne fait pas partie du nom.
const _linkWords = {'de', 'du', 'des', 'of'};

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
  return _numberWords[word] ?? _numberWords[word.toLowerCase()];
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
  if ((quantity != null || unit != null) && rest.isNotEmpty) {
    final first = rest.first.toLowerCase();
    if (_linkWords.contains(first) && rest.length > 1) {
      rest.removeAt(0);
    } else if (first.startsWith("d'") || first.startsWith('d’')) {
      rest[0] = rest.first.substring(2);
    }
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
