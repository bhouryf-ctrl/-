import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Carte blanche à ombre douce (le nom est conservé pour limiter les changements).
class StickerBox extends StatelessWidget {
  const StickerBox({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.shadow = 1,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// 0 : sans ombre (encart teinté), sinon ombre douce.
  final double shadow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: shadow == 0 || dark ? null : AppTheme.cardShadow),
      child: Material(
        color: color ?? Theme.of(context).colorScheme.surface,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Pastille teintée : fond clair de la couleur, texte dans la couleur foncée.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = Color.lerp(color, Colors.black, .45)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: AppTheme.font, fontWeight: FontWeight.w600, fontSize: 12.5, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo de l'application (koffa).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 120});
  final double size;

  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/brand/logo.png', width: size, height: size, excludeFromSemantics: true);
}
