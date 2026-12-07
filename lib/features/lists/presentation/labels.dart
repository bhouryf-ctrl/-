import '../../../l10n/gen/app_localizations.dart';
import '../domain/models.dart';

extension ListLabels on AppLocalizations {
  String listStatus(ListStatus s) => switch (s) {
        ListStatus.draft => listStatusDraft,
        ListStatus.sent => listStatusSent,
        ListStatus.shopping => listStatusShopping,
        ListStatus.done => listStatusDone,
      };

  String unit(ItemUnit u) => switch (u) {
        ItemUnit.kg => unitKg,
        ItemUnit.g => unitG,
        ItemUnit.piece => unitPiece,
        ItemUnit.l => unitL,
        ItemUnit.pack => unitPack,
      };

  String substitution(SubstitutionRule r) => switch (r) {
        SubstitutionRule.none => substitutionNone,
        SubstitutionRule.sameBrand => substitutionSameBrand,
        SubstitutionRule.shopperChoice => substitutionShopperChoice,
      };
}

/// « 1.5 » plutôt que « 1.50 », « 5 » plutôt que « 5.0 ».
String formatQuantity(num q) {
  if (q == q.roundToDouble()) return q.toInt().toString();
  return q.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
}
