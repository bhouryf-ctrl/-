import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../lists/application/lists_providers.dart';
import '../../lists/domain/models.dart';
import '../../lists/presentation/labels.dart';
import '../../substitutions/application/substitution_providers.dart';

/// Récapitulatif : articles pris, remplacés, manquants.
class RecapScreen extends ConsumerWidget {
  const RecapScreen({super.key, required this.listId});
  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subs = ref.watch(latestSubstitutionsProvider(listId));
    return Scaffold(
      appBar: AppBar(title: Text(t.recapTitle)),
      body: AsyncView<List<ListItem>>(
        value: ref.watch(listItemsProvider(listId)),
        onRetry: () => ref.invalidate(listItemsProvider(listId)),
        data: (items) {
          final sections = [
            (ItemStatus.found, t.recapFound, AppColors.green),
            (ItemStatus.substituted, t.recapSubstituted, AppColors.sky),
            (ItemStatus.missing, t.recapMissing, AppColors.coral),
            (ItemStatus.pending, t.recapPending, AppColors.muted),
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(t.recapThanks, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(children: [
                for (final (status, label, color) in sections.take(3))
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: StickerBox(
                        color: color.withValues(alpha: .1),
                        shadow: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(children: [
                          Text('${items.where((i) => i.status == status).length}',
                              key: Key('recap-${status.name}'),
                              style: theme.textTheme.headlineMedium?.copyWith(color: color)),
                          Text(label, style: theme.textTheme.labelLarge),
                        ]),
                      ),
                    ),
                  ),
              ]),
              for (final (status, label, color) in sections)
                if (items.any((i) => i.status == status)) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 22, bottom: 8),
                    child: Pill(label: label, color: color),
                  ),
                  for (final i in items.where((i) => i.status == status))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(i.label),
                      // Ce qui a été pris à la place.
                      subtitle: status == ItemStatus.substituted && subs[i.id] != null
                          ? Text(subs[i.id]!.label)
                          : null,
                      trailing: Text('${formatQuantity(i.quantity)} ${t.unit(i.unit)}'),
                    ),
                ],
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('recapBack'),
                onPressed: () => context.go(Routes.lists),
                child: Text(t.recapBackToLists),
              ),
            ],
          );
        },
      ),
    );
  }
}
