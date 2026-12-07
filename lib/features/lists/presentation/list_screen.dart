import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/lists_providers.dart';
import '../domain/models.dart';
import 'labels.dart';
import 'lists_screen.dart' show EmptyState;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sticker.dart';

/// Liste côté demandeur : articles groupés par catégorie, en temps réel.
class ListScreen extends ConsumerWidget {
  const ListScreen({super.key, required this.listId});
  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final title = ref.watch(householdListsProvider).value
            ?.where((l) => l.id == listId)
            .firstOrNull
            ?.title ??
        '';
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AsyncView<List<ListItem>>(
        value: ref.watch(listItemsProvider(listId)),
        onRetry: () => ref.invalidate(listItemsProvider(listId)),
        data: (items) {
          if (items.isEmpty) return EmptyState(title: t.listEmptyItems, subtitle: t.listEmptyItemsHint);
          final groups = groupByCategory(items, categories);
          final order = [for (final c in categories) c.id];
          Color colorOf(Category? c) => c == null
              ? const Color(0xFFDADADA)
              : AppColors.categoryPalette[order.indexOf(c.id) % AppColors.categoryPalette.length];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
            children: [
              for (final (cat, catItems) in groups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 10),
                  child: Row(children: [
                    Pill(label: cat?.nameAr ?? t.uncategorized, color: colorOf(cat)),
                    const SizedBox(width: 8),
                    Text('${catItems.length}', style: Theme.of(context).textTheme.labelMedium),
                  ]),
                ),
                for (final item in catItems)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _ItemTile(item: item)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addItem'),
        onPressed: () => context.push(Routes.newItem(listId)),
        icon: const Icon(Icons.add),
        label: Text(t.addItem),
      ),
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});
  final ListItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = item.product;
    final details = [
      if ((p.brand ?? '').isNotEmpty) p.brand!,
      if ((p.variant ?? '').isNotEmpty) p.variant!,
      if (p.sizeValue != null) '${formatQuantity(p.sizeValue!)} ${p.sizeUnit ?? ''}'.trim(),
    ].join(' · ');

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(22)),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(listsRepositoryProvider).deleteItem(item.id!);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.itemDeleted(item.label))));
      },
      child: StickerBox(
        shadow: 3,
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        onTap: () => context.push(Routes.item(item.listId, item.id!)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.label, style: Theme.of(context).textTheme.titleMedium),
              if (details.isNotEmpty)
                Text(details, style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ]),
          ),
          if (item.photoPath != null)
            const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.photo_outlined)),
          _QuantityBubble(quantity: formatQuantity(item.quantity), unit: t.unit(item.unit)),
        ]),
      ),
    );
  }
}


class _QuantityBubble extends StatelessWidget {
  const _QuantityBubble({required this.quantity, required this.unit});
  final String quantity;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 64),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: AppColors.straw,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.ink, width: 1.8),
        ),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(quantity, style: const TextStyle(fontFamily: AppTheme.display, fontWeight: FontWeight.w700,
            fontSize: 18, height: 1.3, color: AppColors.ink)),
        Text(unit, style: const TextStyle(fontFamily: AppTheme.body, fontWeight: FontWeight.w800,
            fontSize: 13, height: 1, color: AppColors.ink)),
      ]),
    );
  }
}
