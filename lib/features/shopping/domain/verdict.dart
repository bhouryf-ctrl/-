import '../../lists/domain/models.dart';

/// Verdict du scan en rayon (SPEC) : vert, orange ou rouge.
enum Verdict {
  /// Le code-barres scanné est celui de l'article.
  match,

  /// Même marque et même gamme, mais format ou variante différents.
  close,

  /// Autre produit.
  different,
}

/// Résultat d'un scan : verdict et article concerné (null si aucun article ne correspond).
class ScanOutcome {
  const ScanOutcome(this.verdict, this.item, {this.scanned});
  final Verdict verdict;
  final ListItem? item;

  /// Produit lu pour ce code-barres, s'il est connu.
  final ProductDetails? scanned;
}

String _norm(String? s) => (s ?? '')
    .toLowerCase()
    .replaceAll(RegExp(r"[’'`]"), '')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

/// Mots du nom sans les formats (« 1.5 l », « 500g ») ni les mots trop courts.
Set<String> _rangeWords(String? name) => _norm(name)
    .split(' ')
    .where((w) => w.length > 1 && !RegExp(r'^\d+([.,]\d+)?(g|kg|ml|cl|l)?$').hasMatch(w))
    .toSet();

bool sameBrand(ProductDetails a, ProductDetails b) {
  final x = _norm(a.brand), y = _norm(b.brand);
  return x.isNotEmpty && x == y;
}

/// Même gamme : les mots du nom (hors format) se recoupent largement.
bool sameRange(ProductDetails a, ProductDetails b) {
  final x = _rangeWords(a.name), y = _rangeWords(b.name);
  if (x.isEmpty || y.isEmpty) return false;
  final common = x.intersection(y).length;
  final smaller = x.length < y.length ? x.length : y.length;
  return common / smaller >= 0.6;
}

/// Verdict pour un article donné : le code-barres scanné, et le produit lu pour ce code s'il est connu.
Verdict verdictFor(ListItem item, String barcode, ProductDetails? scanned) {
  final expected = item.product;
  if (expected.barcode != null && expected.barcode == barcode) return Verdict.match;
  if (scanned == null) return Verdict.different;
  if (scanned.barcode != null && scanned.barcode == expected.barcode) return Verdict.match;
  if (sameBrand(expected, scanned) && sameRange(expected, scanned)) return Verdict.close;
  return Verdict.different;
}

/// Scan sans article choisi : on cherche d'abord l'article exact, puis un article proche.
/// Les articles déjà trouvés passent après ceux qui restent.
ScanOutcome verdictForList(List<ListItem> items, String barcode, ProductDetails? scanned) {
  final ordered = [
    ...items.where((i) => i.status == ItemStatus.pending),
    ...items.where((i) => i.status != ItemStatus.pending),
  ];
  for (final i in ordered) {
    if (verdictFor(i, barcode, scanned) == Verdict.match) return ScanOutcome(Verdict.match, i, scanned: scanned);
  }
  for (final i in ordered) {
    if (verdictFor(i, barcode, scanned) == Verdict.close) return ScanOutcome(Verdict.close, i, scanned: scanned);
  }
  return ScanOutcome(Verdict.different, null, scanned: scanned);
}
