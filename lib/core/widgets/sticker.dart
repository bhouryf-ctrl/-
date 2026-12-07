import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Carte façon autocollant : contour encre et ombre décalée sans flou.
class StickerBox extends StatelessWidget {
  const StickerBox({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.shadow = 4,
    this.onTap,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double shadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.outline;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: ink, width: 2),
    );
    return Container(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [BoxShadow(color: ink, offset: Offset(0, shadow))],
      ),
      child: Material(
        color: color ?? Theme.of(context).colorScheme.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// Pastille colorée (catégorie, statut).
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final dark = color.computeLuminance() < .45;
    final fg = dark ? Colors.white : AppColors.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: ShapeDecoration(
        color: color,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.ink, width: 1.6)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 4)],
        Text(label, style: TextStyle(fontFamily: AppTheme.body, fontWeight: FontWeight.w800, fontSize: 14, color: fg)),
      ]),
    );
  }
}

/// Logo de l'application (koffa).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 120});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/brand/logo.png',
        width: size,
        height: size,
        excludeFromSemantics: true,
      );
}
