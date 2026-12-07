/// Modèles du domaine « listes », alignés sur le schéma Supabase.
library;

enum ListStatus { draft, sent, shopping, done }

enum ItemUnit { kg, g, piece, l, pack }

enum SubstitutionRule { none, sameBrand, shopperChoice }

enum ItemStatus { pending, found, substituted, missing }

T _enumByName<T extends Enum>(List<T> values, String? raw, T fallback) =>
    values.firstWhere((v) => v.name == raw, orElse: () => fallback);

extension SubstitutionRuleDb on SubstitutionRule {
  String get db => switch (this) {
        SubstitutionRule.none => 'none',
        SubstitutionRule.sameBrand => 'same_brand',
        SubstitutionRule.shopperChoice => 'shopper_choice',
      };

  static SubstitutionRule parse(String? raw) => switch (raw) {
        'same_brand' => SubstitutionRule.sameBrand,
        'shopper_choice' => SubstitutionRule.shopperChoice,
        _ => SubstitutionRule.none,
      };
}

num? _num(Object? v) => v is num ? v : (v is String ? num.tryParse(v) : null);

class Category {
  const Category({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.sortOrder,
  });

  final String id;
  final String slug;
  final String nameAr;
  final int sortOrder;

  static const fallbackSlug = 'other';

  factory Category.fromRow(Map<String, dynamic> r) => Category(
        id: r['id'] as String,
        slug: r['slug'] as String,
        nameAr: r['name_ar'] as String,
        sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
      );
}

class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.householdId,
    required this.title,
    required this.status,
    required this.updatedAt,
    this.shopperId,
  });

  final String id;
  final String householdId;
  final String title;
  final ListStatus status;
  final DateTime updatedAt;

  /// Conjoint qui fait les courses (mode courses).
  final String? shopperId;

  factory ShoppingList.fromRow(Map<String, dynamic> r) => ShoppingList(
        id: r['id'] as String,
        householdId: r['household_id'] as String,
        title: r['title'] as String,
        status: _enumByName(ListStatus.values, r['status'] as String?, ListStatus.draft),
        updatedAt: DateTime.parse(r['updated_at'] as String),
        shopperId: r['shopper_id'] as String?,
      );
}

/// Détails produit d'un article (marque, variante, format).
/// Produit lié à un article : catalogue Open Food Facts, proposition web ou photo
/// enregistrée par `lookup-product`, ou fiche saisie à la main (`manual`).
class ProductDetails {
  const ProductDetails({
    this.id,
    this.name,
    this.brand,
    this.variant,
    this.sizeValue,
    this.sizeUnit,
    this.barcode,
    this.imageUrl,
    this.source,
    this.sourceUrl,
  });

  final String? id;
  final String? name;
  final String? brand;
  final String? variant;
  final num? sizeValue;
  final String? sizeUnit;
  final String? barcode;
  final String? imageUrl;

  /// off, web, photo ou manual ; null tant que le produit n'est pas lu.
  final String? source;
  final String? sourceUrl;

  bool get isEmpty =>
      (brand ?? '').isEmpty &&
      (variant ?? '').isEmpty &&
      sizeValue == null &&
      (barcode ?? '').isEmpty &&
      (imageUrl ?? '').isEmpty;

  /// Fiche trouvée par lookup-product (et non saisie à la main).
  bool get isLookedUp => source != null && source != 'manual';

  /// Même marque, variante et format : sert à savoir si l'utilisateur a modifié la fiche.
  bool sameDetailsAs(ProductDetails o) =>
      (brand ?? '') == (o.brand ?? '') &&
      (variant ?? '') == (o.variant ?? '') &&
      sizeValue == o.sizeValue &&
      (sizeUnit ?? '') == (o.sizeUnit ?? '');

  ProductDetails copyWith({
    String? id,
    String? brand,
    String? variant,
    num? sizeValue,
    String? sizeUnit,
    String? source,
    bool clearId = false,
  }) =>
      ProductDetails(
        id: clearId ? null : (id ?? this.id),
        name: name,
        brand: brand ?? this.brand,
        variant: variant ?? this.variant,
        sizeValue: sizeValue ?? this.sizeValue,
        sizeUnit: sizeUnit ?? this.sizeUnit,
        barcode: barcode,
        imageUrl: imageUrl,
        source: source ?? this.source,
        sourceUrl: sourceUrl,
      );

  /// Lit une ligne `products` ou une réponse de lookup-product (mêmes noms de champs).
  factory ProductDetails.fromRow(Map<String, dynamic> r) => ProductDetails(
        id: r['id'] as String?,
        name: r['name'] as String?,
        brand: r['brand'] as String?,
        variant: r['variant'] as String?,
        sizeValue: _num(r['size_value']),
        sizeUnit: r['size_unit'] as String?,
        barcode: r['barcode'] as String?,
        imageUrl: r['image_url'] as String?,
        source: r['source'] as String?,
        sourceUrl: r['source_url'] as String?,
      );

  /// Format envoyé à lookup-product (mode save).
  Map<String, dynamic> toJson() => {
        'name': name,
        'brand': brand,
        'variant': variant,
        'size_value': sizeValue,
        'size_unit': sizeUnit,
        'barcode': barcode,
        'image_url': imageUrl,
        'source': source,
        'source_url': sourceUrl,
      };

  /// Copie complète pour la base locale (id compris).
  Map<String, dynamic> toLocalJson() => {'id': id, ...toJson()};

  /// Libellé court (« Safia Eau 1.5 l »), le même que celui du serveur pour `exclude`.
  String describe() => [
        brand,
        name,
        variant,
        if (sizeValue != null) '${_fmt(sizeValue!)} ${sizeUnit ?? ''}'.trim(),
      ].whereType<String>().where((s) => s.isNotEmpty).join(' ').trim();
}

String _fmt(num n) => n == n.roundToDouble() ? n.toInt().toString() : n.toString();

class ListItem {
  const ListItem({
    this.id,
    required this.listId,
    required this.label,
    this.categoryId,
    this.quantity = 1,
    this.unit = ItemUnit.piece,
    this.criteria,
    this.note,
    this.photoPath,
    this.maxPrice,
    this.substitutionRule = SubstitutionRule.none,
    this.status = ItemStatus.pending,
    this.position = 0,
    this.product = const ProductDetails(),
  });

  final String? id;
  final String listId;
  final String label;
  final String? categoryId;
  final num quantity;
  final ItemUnit unit;
  final String? criteria;
  final String? note;

  /// Chemin dans le bucket privé `item-photos` (`<household_id>/<uuid>.jpg`).
  final String? photoPath;
  final num? maxPrice;
  final SubstitutionRule substitutionRule;
  final ItemStatus status;
  final int position;
  final ProductDetails product;

  ListItem withStatus(ItemStatus s) => copyWith(status: s);

  factory ListItem.fromRow(Map<String, dynamic> r, {ProductDetails? product}) => ListItem(
        id: r['id'] as String,
        listId: r['list_id'] as String,
        label: r['label'] as String,
        categoryId: r['category_id'] as String?,
        quantity: _num(r['quantity']) ?? 1,
        unit: _enumByName(ItemUnit.values, r['unit'] as String?, ItemUnit.piece),
        criteria: r['criteria'] as String?,
        note: r['note'] as String?,
        photoPath: r['photo_url'] as String?,
        maxPrice: _num(r['max_price']),
        substitutionRule: SubstitutionRuleDb.parse(r['substitution_rule'] as String?),
        status: _enumByName(ItemStatus.values, r['status'] as String?, ItemStatus.pending),
        position: (r['position'] as num?)?.toInt() ?? 0,
        product: product ?? ProductDetails(id: r['product_id'] as String?),
      );

  ListItem copyWith({String? id, String? listId, ItemStatus? status, int? position}) => ListItem(
        id: id ?? this.id,
        listId: listId ?? this.listId,
        label: label,
        categoryId: categoryId,
        quantity: quantity,
        unit: unit,
        criteria: criteria,
        note: note,
        photoPath: photoPath,
        maxPrice: maxPrice,
        substitutionRule: substitutionRule,
        status: status ?? this.status,
        position: position ?? this.position,
        product: product,
      );

  /// Copie complète pour la base locale et la file d'attente hors-ligne.
  Map<String, dynamic> toLocalJson() => {
        'id': id,
        ...toRow(productId: product.id),
        'status': status.name,
        'product': product.toLocalJson(),
      };

  factory ListItem.fromLocalJson(Map<String, dynamic> j) => ListItem.fromRow(
        j,
        product: ProductDetails.fromRow((j['product'] as Map?)?.cast<String, dynamic>() ?? const {}),
      );

  /// Colonnes écrites dans `list_items` (le produit est géré à part).
  Map<String, dynamic> toRow({String? productId}) => {
        'list_id': listId,
        'label': label.trim(),
        'category_id': categoryId,
        'quantity': quantity,
        'unit': unit.name,
        'criteria': _blankToNull(criteria),
        'note': _blankToNull(note),
        'photo_url': photoPath,
        'max_price': maxPrice,
        'substitution_rule': substitutionRule.db,
        'position': position,
        'product_id': productId,
      };
}

String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

/// Regroupe les articles par catégorie, dans l'ordre des catégories ;
/// les articles sans catégorie connue vont à la fin.
List<(Category?, List<ListItem>)> groupByCategory(
    List<ListItem> items, List<Category> categories) {
  final byId = {for (final c in categories) c.id: c};
  final groups = <String?, List<ListItem>>{};
  for (final item in items) {
    final key = byId.containsKey(item.categoryId) ? item.categoryId : null;
    groups.putIfAbsent(key, () => []).add(item);
  }
  final ordered = [...categories]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return [
    for (final c in ordered)
      if (groups[c.id] case final list?) (c, list..sort((a, b) => a.position.compareTo(b.position))),
    if (groups[null] case final rest?) (null, rest),
  ];
}
