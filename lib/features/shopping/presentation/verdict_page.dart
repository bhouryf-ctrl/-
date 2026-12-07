import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../products/presentation/product_widgets.dart';
import '../application/shopping_providers.dart';
import '../domain/verdict.dart';

/// Ce que l'acheteur décide après le verdict.
enum VerdictAction { putInBasket, takeAnyway, propose, rescan, back }

Color verdictColor(Verdict v) => switch (v) {
  // Fonds foncés : le texte blanc reste lisible (contraste AA).
  Verdict.match => AppColors.greenDark,
  Verdict.close => AppColors.straw,
  Verdict.different => AppColors.coralDark,
};

/// Résultat du scan en plein écran : couleur, icône, texte, son et vibration (F06).
class VerdictPage extends ConsumerStatefulWidget {
  const VerdictPage({super.key, required this.outcome, this.canPropose = false});
  final ScanOutcome outcome;

  /// Le produit scanné peut être proposé comme remplacement (F08).
  final bool canPropose;

  @override
  ConsumerState<VerdictPage> createState() => _VerdictPageState();
}

class _VerdictPageState extends ConsumerState<VerdictPage> {
  @override
  void initState() {
    super.initState();
    ref.read(verdictFeedbackProvider).play(widget.outcome.verdict);
    // Lecteur d'écran : annoncer le verdict tout de suite.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final t = AppLocalizations.of(context);
      final title = switch (widget.outcome.verdict) {
        Verdict.match => t.verdictMatchTitle,
        Verdict.close => t.verdictCloseTitle,
        Verdict.different => t.verdictDifferentTitle,
      };
      SemanticsService.sendAnnouncement(View.of(context), title, Directionality.of(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = widget.outcome;
    final color = verdictColor(o.verdict);
    final onColor = o.verdict == Verdict.close ? AppColors.ink : Colors.white;
    final (icon, title, body) = switch (o.verdict) {
      Verdict.match => (Icons.check_circle_rounded, t.verdictMatchTitle, t.verdictMatchBody),
      Verdict.close => (Icons.error_rounded, t.verdictCloseTitle, t.verdictCloseBody),
      Verdict.different => (
        Icons.cancel_rounded,
        t.verdictDifferentTitle,
        o.item == null ? t.verdictNotInList : t.verdictDifferentBody,
      ),
    };
    final scanned = o.scanned?.describe();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      key: Key('verdict-${o.verdict.name}'),
      backgroundColor: color,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // Petit écran ou grande police : l'icône rétrécit et la page défile,
            // les boutons restent toujours atteignables.
            final compact = box.maxHeight < 700;
            final actions = <Widget>[
              if (o.verdict == Verdict.match && o.item != null)
                _Action(
                  key: const Key('verdictPutInBasket'),
                  label: t.verdictMatchAction,
                  filled: true,
                  color: onColor,
                  onPressed: () => Navigator.of(context).pop(VerdictAction.putInBasket),
                ),
              if (o.verdict == Verdict.close && o.item != null)
                _Action(
                  key: const Key('verdictTakeAnyway'),
                  label: t.verdictTakeAnyway,
                  filled: true,
                  color: onColor,
                  onPressed: () => Navigator.of(context).pop(VerdictAction.takeAnyway),
                ),
              if (o.verdict != Verdict.match && widget.canPropose)
                _Action(
                  key: const Key('verdictPropose'),
                  label: t.verdictPropose,
                  filled: !(o.verdict == Verdict.close && o.item != null),
                  color: onColor,
                  onPressed: () => Navigator.of(context).pop(VerdictAction.propose),
                ),
              if (o.verdict != Verdict.match)
                _Action(
                  key: const Key('verdictRescan'),
                  label: t.verdictRescan,
                  filled: !widget.canPropose && !(o.verdict == Verdict.close && o.item != null),
                  color: onColor,
                  onPressed: () => Navigator.of(context).pop(VerdictAction.rescan),
                ),
              _Action(
                key: const Key('verdictBack'),
                label: t.verdictBack,
                filled: false,
                color: onColor,
                onPressed: () => Navigator.of(context).pop(VerdictAction.back),
              ),
            ];
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, compact ? 16 : 32, 24, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - (compact ? 36 : 52)),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Spacer(),
                      Icon(icon, size: compact ? 88 : 128, color: onColor),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(color: onColor),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: text.titleMedium?.copyWith(color: onColor),
                      ),
                      SizedBox(height: compact ? 16 : 28),
                      if (o.item != null || scanned != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            children: [
                              if (o.item?.product.imageUrl != null || o.scanned?.imageUrl != null)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 12),
                                  child: ProductImage(url: o.scanned?.imageUrl ?? o.item?.product.imageUrl, size: 56),
                                ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (o.item != null) Text(t.verdictExpected(o.item!.label), style: text.titleSmall),
                                    Text(
                                      t.verdictScanned(
                                        scanned == null || scanned.isEmpty ? t.verdictUnknownProduct : scanned,
                                      ),
                                      style: text.bodyMedium?.copyWith(color: AppColors.muted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Spacer(),
                      SizedBox(height: compact ? 16 : 24),
                      for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(height: 10), a],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({super.key, required this.label, required this.filled, required this.color, required this.onPressed});
  final String label;
  final bool filled;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final style =
        (filled
                ? FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.ink)
                : OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color, width: 1.6),
                  ))
            .copyWith(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)));
    return SizedBox(
      width: double.infinity,
      child: filled
          ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
          : OutlinedButton(style: style, onPressed: onPressed, child: Text(label)),
    );
  }
}
