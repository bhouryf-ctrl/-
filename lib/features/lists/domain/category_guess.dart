/// Devine le rayon d'un article saisi en texte libre (ajout rapide).
///
/// Petit dictionnaire local, sans réseau : derja, arabe et quelques mots français.
/// Un mot inconnu renvoie `null` et l'article va dans « حاجات أخرى ».
library;

const _words = <String, List<String>>{
  'fruits': [
    'تفاح', 'بنان', 'موز', 'برتقال', 'قارص', 'ليم', 'عنب', 'فراولة', 'فريز', 'دلاع', 'بطيخ', 'خوخ', 'مشمش', //
    'إجاص', 'بوقة', 'رمان', 'تمر', 'دقلة', 'كيوي', 'أناناس', 'كرموس', 'هندي',
    'pomme', 'banane', 'orange', 'citron', 'raisin', 'fraise', 'pastèque', 'melon', 'pêche', 'poire', 'datte',
  ],
  'legumes': [
    'طماطم', 'طماطة', 'بطاطا', 'بصل', 'ثوم', 'فلفل', 'سفنارية', 'جزر', 'خيار', 'فقوس', 'قرع', 'كوسة', 'باذنجان', //
    'بدنجال', 'سلاطة', 'خس', 'معدنوس', 'كرافس', 'لوبيا', 'جلبانة', 'كرنب', 'شفلور', 'لفت', 'قنارية', 'نعناع', //
    'tomate', 'pomme de terre', 'oignon', 'ail', 'poivron', 'carotte', 'concombre', 'courgette', 'aubergine',
    'salade', 'persil',
  ],
  'boucherie': [
    'لحم', 'علوش', 'بقري', 'دجاج', 'جاج', 'ديك', 'كبدة', 'مرقاز', 'كفتة', 'قديد', 'صدر', 'فخذ', //
    'viande', 'poulet', 'boeuf', 'bœuf', 'agneau', 'merguez', 'dinde', 'steak',
  ],
  'poissonnerie': [
    'حوت', 'سردينة', 'تن', 'قمبري', 'كلمار', 'قاروص', 'وراطة', 'مناني', //
    'poisson', 'sardine', 'crevette', 'calamar', 'saumon', 'dorade',
  ],
  'cremerie': [
    'حليب', 'ياغرت', 'ياورت', 'ياغورت', 'جبن', 'فرماج', 'زبدة', 'لبن', 'رايب', 'ريكوتة', 'بيض', 'عظم', 'كريمة', //
    'lait', 'yaourt', 'fromage', 'beurre', 'oeuf', 'œuf', 'crème',
  ],
  'boulangerie': [
    'خبز', 'خبزة', 'باقات', 'باڨات', 'كسكروت', 'ملاوي', 'مبسس', 'كعك', 'قاطو', 'كرواسون', //
    'pain', 'baguette', 'croissant', 'gâteau', 'brioche',
  ],
  'epicerie': [
    'زيت', 'سكر', 'ملح', 'فارينة', 'دقيق', 'سميد', 'كسكسي', 'مقرونة', 'عجين', 'رز', 'روز', 'طماطم معلبة', 'هريسة', //
    'تابل', 'كمون', 'فلفل أكحل', 'قهوة', 'تاي', 'شاي', 'شكلاطة', 'معجون', 'عسل', 'حمص', 'عدس', 'فول', 'تن معلب', //
    'huile', 'sucre', 'sel', 'farine', 'semoule', 'couscous', 'pâtes', 'riz', 'harissa', 'café', 'thé',
    'chocolat', 'confiture', 'miel', 'lentilles', 'pois chiches',
  ],
  'boissons': [
    'ماء', 'قازوز', 'مشروب', 'عصير', 'جوس', 'كولا', 'بوقا', //
    'eau', 'jus', 'soda', 'coca', 'limonade',
  ],
  'surgeles': ['مجمد', 'مجمّد', 'جلاس', 'قلاس', 'بيتزا', 'surgelé', 'glace', 'pizza'],
  'hygiene': [
    'صابون', 'شامبو', 'جافال', 'ديكسان', 'تيد', 'معجون سنان', 'فرشة', 'كلينكس', 'بابيي', 'ورق', 'سبونج', 'بروسة', //
    'مسّاكة', 'مسحوق', 'غسيل', 'ديو', 'savon', 'shampoing', 'javel', 'lessive', 'dentifrice', 'mouchoir',
    'papier toilette', 'éponge', 'liquide vaisselle',
  ],
  'bebe': ['حفاظات', 'كوش', 'ليكوش', 'ببرونة', 'حليب صغار', 'سيريلاك', 'couches', 'biberon', 'lingettes', 'bébé'],
};

String _normalize(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[ً-ْـ]'), '') // voyelles et tatwil
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .trim();

final _index = [
  for (final e in _words.entries)
    for (final w in e.value) (_normalize(w), e.key),
]..sort((a, b) => b.$1.length.compareTo(a.$1.length)); // le mot le plus long d'abord (« حليب صغار » avant « حليب »)

/// Rayon (slug) deviné pour [label], ou `null`.
String? guessCategorySlug(String label) {
  final text = _normalize(label);
  if (text.isEmpty) return null;
  final words = text.split(RegExp(r'\s+')).toSet();
  for (final (word, slug) in _index) {
    final hit = word.contains(' ') ? text.contains(word) : words.contains(word) || _prefixed(words, word);
    if (hit) return slug;
  }
  return null;
}

/// « الطماطم », « بالحليب » : l'article ou la préposition collés au mot.
bool _prefixed(Set<String> words, String word) {
  for (final p in const ['ال', 'بال', 'وال', 'لل']) {
    if (words.contains('$p$word')) return true;
  }
  return false;
}
