import 'models.dart';

/// Article pré-rempli avant d'ouvrir la fiche : saisie rapide, scan ou proposition choisie.
class ItemDraft {
  const ItemDraft({
    this.label = '',
    this.quantity = 1,
    this.unit = ItemUnit.piece,
    this.unitGuessed = false,
    this.product = const ProductDetails(),
  });

  final String label;
  final num quantity;
  final ItemUnit unit;

  /// L'unité n'a pas été dite : la fiche la signale comme à confirmer (F16).
  final bool unitGuessed;
  final ProductDetails product;
}
