import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../lists/domain/models.dart';
import '../../lists/presentation/labels.dart';
import '../data/product_lookup_repository.dart';

String productSourceText(AppLocalizations t, String? source) => switch (source) {
      'off' => t.productSourceOff,
      'web' => t.productSourceWeb,
      'photo' => t.productSourcePhoto,
      _ => t.productSourceManual,
    };

String lookupFailureText(AppLocalizations t, Object error) => switch (error) {
      LookupFailure(kind: LookupFailureKind.notFound) => t.proposalsNone,
      LookupFailure(kind: LookupFailureKind.badLink) => t.lookupBadLink,
      LookupFailure(kind: LookupFailureKind.unavailable) => t.lookupUnavailable,
      _ => t.lookupError,
    };

/// « Safia · 1.5 l » : marque, variante et format.
String productDetailsLine(ProductDetails p) => [
      if ((p.brand ?? '').isNotEmpty) p.brand!,
      if ((p.variant ?? '').isNotEmpty) p.variant!,
      if (p.sizeValue != null) '${formatQuantity(p.sizeValue!)} ${p.sizeUnit ?? ''}'.trim(),
    ].join(' · ');

/// Photo d'un produit (URL publique) avec un repli sobre si elle ne charge pas.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.size = 56, this.radius = 12});
  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      color: AppColors.field,
      alignment: Alignment.center,
      child: Icon(Icons.shopping_basket_outlined, color: AppColors.muted, size: size * 0.45),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? placeholder
          : Container(
              width: size,
              height: size,
              color: Colors.white,
              child: Image.network(
                url!,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => placeholder,
                loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
              ),
            ),
    );
  }
}

/// En-tête de fiche : photo, nom, détails et origine du produit.
class ProductHeader extends StatelessWidget {
  const ProductHeader({super.key, required this.product});
  final ProductDetails product;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = productDetailsLine(product);
    return Row(children: [
      ProductImage(url: product.imageUrl, size: 84, radius: 16),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if ((product.name ?? '').isNotEmpty) Text(product.name!, style: theme.textTheme.titleMedium),
          if (details.isNotEmpty) Text(details, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            productSourceText(t, product.source),
            style: theme.textTheme.labelSmall?.copyWith(color: AppColors.muted),
          ),
        ]),
      ),
    ]);
  }
}
