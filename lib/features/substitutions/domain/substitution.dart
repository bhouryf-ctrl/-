/// Proposition de remplacement faite en rayon (table `substitutions`, F08).
library;

enum SubstitutionStatus { pending, accepted, refused, autoApplied }

class Substitution {
  const Substitution({
    required this.id,
    required this.itemId,
    required this.label,
    required this.status,
    required this.createdAt,
    this.listId,
    this.productId,
    this.brand,
    this.photo,
    this.expiresAt,
    this.decidedAt,
  });

  final String id;
  final String itemId;
  final String? listId;
  final String? productId;
  final String label;
  final String? brand;

  /// URL d'image produit (`http…`) ou chemin dans le bucket `item-photos`.
  final String? photo;
  final SubstitutionStatus status;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final DateTime? decidedAt;

  bool get isPending => status == SubstitutionStatus.pending;

  /// Minutes restantes avant que la règle de l'article s'applique (F09).
  int minutesLeft(DateTime now) {
    final end = expiresAt;
    if (end == null) return 0;
    final s = end.difference(now).inSeconds;
    return s <= 0 ? 0 : (s / 60).ceil();
  }

  static SubstitutionStatus parseStatus(String? raw) => switch (raw) {
        'accepted' => SubstitutionStatus.accepted,
        'refused' => SubstitutionStatus.refused,
        'auto_applied' => SubstitutionStatus.autoApplied,
        _ => SubstitutionStatus.pending,
      };

  factory Substitution.fromRow(Map<String, dynamic> r) => Substitution(
        id: r['id'] as String,
        itemId: r['item_id'] as String,
        listId: r['list_id'] as String?,
        productId: r['proposed_product_id'] as String?,
        label: (r['proposed_label'] as String?) ?? '',
        brand: r['proposed_brand'] as String?,
        photo: r['photo_url'] as String?,
        status: parseStatus(r['status'] as String?),
        createdAt: DateTime.parse(r['created_at'] as String),
        expiresAt: r['expires_at'] == null ? null : DateTime.parse(r['expires_at'] as String),
        decidedAt: r['decided_at'] == null ? null : DateTime.parse(r['decided_at'] as String),
      );
}

/// Dernière proposition de chaque article d'une liste.
Map<String, Substitution> latestByItem(List<Substitution> subs) {
  final out = <String, Substitution>{};
  for (final s in subs) {
    final prev = out[s.itemId];
    if (prev == null || s.createdAt.isAfter(prev.createdAt)) out[s.itemId] = s;
  }
  return out;
}
