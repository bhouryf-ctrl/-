import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../lists/application/lists_providers.dart';
import '../../lists/presentation/labels.dart';
import '../../products/presentation/product_widgets.dart';
import '../../shopping/presentation/shopping_screen.dart' show ItemPhoto;
import '../application/substitution_providers.dart';
import '../data/substitutions_repository.dart';
import '../domain/substitution.dart';
import 'substitution_widgets.dart';

/// Décision du demandeur sur un remplacement, en un geste (F08).
class SubstitutionScreen extends ConsumerStatefulWidget {
  const SubstitutionScreen({super.key, required this.listId, required this.substitutionId});
  final String listId;
  final String substitutionId;

  @override
  ConsumerState<SubstitutionScreen> createState() => _SubstitutionScreenState();
}

class _SubstitutionScreenState extends ConsumerState<SubstitutionScreen> {
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Le temps restant se met à jour tout seul.
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _decide(bool accept) async {
    final t = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(substitutionsRepositoryProvider).decide(widget.substitutionId, accept: accept);
    } on SubstitutionFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.kind == SubstitutionFailureKind.alreadyDecided
              ? t.substitutionAlreadyDecided
              : t.genericError),
        ));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subs = ref.watch(listSubstitutionsProvider(widget.listId));
    final sub = subs.value?.where((s) => s.id == widget.substitutionId).firstOrNull;
    final item = sub == null
        ? null
        : ref.watch(listItemsProvider(widget.listId)).value?.where((i) => i.id == sub.itemId).firstOrNull;

    if (sub == null || item == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.substitutionTitle)),
        body: Center(child: subs.hasError ? Text(t.genericError) : const CircularProgressIndicator()),
      );
    }

    Widget card(String heading, Widget photo, String title, String? subtitle, Color color) => StickerBox(
          color: color.withValues(alpha: .08),
          shadow: 0,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            photo,
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(heading, style: theme.textTheme.labelMedium?.copyWith(color: AppColors.muted)),
                Text(title, style: theme.textTheme.titleLarge),
                if ((subtitle ?? '').isNotEmpty) Text(subtitle!, style: theme.textTheme.bodyMedium),
              ]),
            ),
          ]),
        );

    final details = productDetailsLine(item.product);
    return Scaffold(
      appBar: AppBar(title: Text(t.substitutionTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            card(
              t.substitutionAsked,
              ItemPhoto(item: item, size: 80),
              item.label,
              [if (details.isNotEmpty) details, '${formatQuantity(item.quantity)} ${t.unit(item.unit)}'].join(' · '),
              AppColors.muted,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Icon(Icons.arrow_downward_rounded, color: AppColors.muted),
            ),
            card(t.substitutionProposed, SubstitutionPhoto(photo: sub.photo, size: 80), sub.label, sub.brand,
                AppColors.straw),
            const SizedBox(height: 20),
            if (sub.isPending) ...[
              Text(t.substitutionTimeLeft(sub.minutesLeft(DateTime.now())),
                  key: const Key('subTimeLeft'), textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
              Text(t.substitutionRuleHint(t.substitution(item.substitutionRule)),
                  textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('subAccept'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: _busy ? null : () => _decide(true),
                icon: const Icon(Icons.check_rounded),
                label: Text(t.substitutionAccept),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('subRefuse'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: _busy ? null : () => _decide(false),
                child: Text(t.substitutionRefuse),
              ),
            ] else
              Center(
                child: Text(
                  switch (sub.status) {
                    SubstitutionStatus.accepted => t.substitutionAccepted,
                    SubstitutionStatus.autoApplied => t.substitutionAutoApplied,
                    _ => t.substitutionRefused,
                  },
                  key: const Key('subResult'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
