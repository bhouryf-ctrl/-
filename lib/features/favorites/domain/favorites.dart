import '../../lists/domain/models.dart';

/// Article déjà acheté, à réajouter en un geste (F12).
class Favorite {
  const Favorite({required this.key, required this.item, required this.count});
  final String key;

  /// Dernière version achetée (quantité, fiche, critères).
  final ListItem item;
  final int count;
}

/// Même article d'une liste à l'autre : même produit (code-barres ou fiche), sinon même nom.
String favoriteKey(ListItem i) {
  final p = i.product;
  if ((p.barcode ?? '').isNotEmpty) return 'b:${p.barcode}';
  if (p.id != null) return 'p:${p.id}';
  return 'l:${i.label.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}';
}

/// [bought] : articles achetés, les listes les plus récentes d'abord.
/// Le plus souvent acheté en premier ; à égalité, le plus récent.
List<Favorite> computeFavorites(List<ListItem> bought, {Set<String> hidden = const {}}) {
  final firstSeen = <String, int>{};
  final latest = <String, ListItem>{};
  final counts = <String, int>{};
  for (final (index, item) in bought.indexed) {
    final key = favoriteKey(item);
    if (hidden.contains(key)) continue;
    firstSeen.putIfAbsent(key, () => index);
    latest.putIfAbsent(key, () => item);
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final keys = latest.keys.toList()
    ..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0 ? byCount : firstSeen[a]!.compareTo(firstSeen[b]!);
    });
  return [for (final k in keys) Favorite(key: k, item: latest[k]!, count: counts[k]!)];
}

/// Copie pour la liste [listId] : nouvel article à chercher, même description.
ListItem copyForList(ListItem item, String listId, {required int position}) => ListItem(
      listId: listId,
      label: item.label,
      categoryId: item.categoryId,
      quantity: item.quantity,
      unit: item.unit,
      criteria: item.criteria,
      note: item.note,
      photoPath: item.photoPath,
      maxPrice: item.maxPrice,
      substitutionRule: item.substitutionRule,
      position: position,
      product: item.product,
    );
