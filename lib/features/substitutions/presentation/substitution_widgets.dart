import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../lists/application/lists_providers.dart';
import '../../products/presentation/product_widgets.dart';
import '../domain/substitution.dart';

/// Photo d'une proposition : image produit (URL) ou photo prise en rayon.
class SubstitutionPhoto extends ConsumerWidget {
  const SubstitutionPhoto({super.key, required this.photo, this.size = 96, this.radius = 16});
  final String? photo;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = photo;
    if (p == null || p.startsWith('http')) return ProductImage(url: p, size: size, radius: radius);
    return FutureBuilder<String>(
      future: ref.read(listsRepositoryProvider).photoUrl(p),
      builder: (_, snap) => ProductImage(url: snap.data, size: size, radius: radius),
    );
  }
}

/// Pastille d'état d'un article qui a une proposition de remplacement.
class SubstitutionPill extends StatelessWidget {
  const SubstitutionPill({super.key, required this.substitution, this.forRequester = false});
  final Substitution substitution;

  /// Côté demandeur, une proposition en attente l'appelle à répondre.
  final bool forRequester;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return switch (substitution.status) {
      SubstitutionStatus.pending => Pill(
          label: forRequester ? t.substitutionPendingPill : t.substitutionWaiting,
          color: AppColors.straw,
          icon: Icons.hourglass_top_rounded,
        ),
      SubstitutionStatus.accepted || SubstitutionStatus.autoApplied =>
        Pill(label: t.recapSubstituted, color: AppColors.sky, icon: Icons.swap_horiz_rounded),
      SubstitutionStatus.refused => const SizedBox.shrink(),
    };
  }
}
