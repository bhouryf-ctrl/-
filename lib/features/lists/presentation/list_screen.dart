import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/application/auth_providers.dart';
import '../../households/application/household_providers.dart';
import '../application/lists_providers.dart';
import '../domain/models.dart';
import 'labels.dart';
import 'lists_screen.dart' show EmptyState;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sticker.dart';
import '../../products/presentation/add_item_flow.dart';
import '../../products/presentation/product_widgets.dart';
import '../../substitutions/application/substitution_providers.dart';
import '../../substitutions/domain/substitution.dart';
import '../../substitutions/presentation/substitution_widgets.dart';

/// Liste côté demandeur : articles groupés par catégorie, en temps réel.
class ListScreen extends ConsumerWidget {
  const ListScreen({super.key, required this.listId});
  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(householdListsProvider).value?.where((l) => l.id == listId).firstOrNull;
    final title = list?.title ?? '';
    final status = list?.status ?? ListStatus.draft;

    Future<void> openShopping() async {
      if (status == ListStatus.done) {
        context.push(Routes.recap(listId));
        return;
      }
      if (status != ListStatus.shopping) {
        // Commencer prévient le conjoint : on demande d'abord, gentiment.
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(t.startShoppingConfirmTitle),
            content: Text(t.startShoppingConfirmBody),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
              FilledButton(
                key: const Key('confirmStartShopping'),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(t.startShoppingConfirm),
              ),
            ],
          ),
        );
        if (ok != true) return;
        await ref
            .read(listsRepositoryProvider)
            .setListStatus(
              listId,
              ListStatus.shopping,
              shopperId: ref.read(authStateProvider).value?.id ?? ref.read(authRepositoryProvider).currentUser?.id,
            );
      }
      if (context.mounted) context.push(Routes.shopping(listId));
    }

    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final subs = ref.watch(latestSubstitutionsProvider(listId));

    Future<void> sendList() async {
      await ref.read(listsRepositoryProvider).setListStatus(listId, ListStatus.sent);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.listSentSnack)));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: TextButton.icon(
              key: const Key('startShopping'),
              onPressed: openShopping,
              icon: Icon(status == ListStatus.done ? Icons.receipt_long_outlined : Icons.shopping_basket_outlined),
              label: Text(switch (status) {
                ListStatus.shopping => t.shoppingOpen,
                ListStatus.done => t.shoppingRecap,
                _ => t.shoppingStart,
              }),
            ),
          ),
        ],
      ),
      body: AsyncView<List<ListItem>>(
        value: ref.watch(listItemsProvider(listId)),
        onRetry: () => ref.invalidate(listItemsProvider(listId)),
        data: (items) {
          if (items.isEmpty) return EmptyState(title: t.listEmptyItems, subtitle: t.listEmptyItemsHint);
          final groups = groupByCategory(items, categories);
          final order = [for (final c in categories) c.id];
          Color colorOf(Category? c) => c == null
              ? AppColors.muted
              : AppColors.categoryPalette[order.indexOf(c.id) % AppColors.categoryPalette.length];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
            children: [
              for (final (cat, catItems) in groups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 10),
                  child: Row(
                    children: [
                      Pill(label: t.categoryName(cat), color: colorOf(cat)),
                      const SizedBox(width: 8),
                      Text('${catItems.length}', style: Theme.of(context).textTheme.labelMedium),
                    ],
                  ),
                ),
                for (final item in catItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ItemTile(item: item, substitution: subs[item.id]),
                  ),
              ],
              if (status == ListStatus.sent)
                // Liste reçue : l'action principale est de commencer les courses.
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: FilledButton.icon(
                    key: const Key('startShoppingBig'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: openShopping,
                    icon: const Icon(Icons.shopping_basket_outlined),
                    label: Text(t.shoppingStart),
                  ),
                ),
              if (status == ListStatus.draft)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: FilledButton.icon(
                    key: const Key('sendList'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: sendList,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(t.sendList),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addItem'),
        onPressed: () => startAddItem(context, ref, listId),
        icon: const Icon(Icons.add),
        label: Text(t.addItem),
      ),
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item, this.substitution});
  final ListItem item;
  final Substitution? substitution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = item.product;
    final details = [
      if ((p.brand ?? '').isNotEmpty) p.brand!,
      if ((p.variant ?? '').isNotEmpty) p.variant!,
      if (p.sizeValue != null) '${formatQuantity(p.sizeValue!)} ${p.sizeUnit ?? ''}'.trim(),
    ].join(' · ');
    final bought = item.status == ItemStatus.found || item.status == ItemStatus.substituted;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(20)),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => deleteWithUndo(context, ref, item),
      child: Semantics(
        customSemanticsActions: {CustomSemanticsAction(label: t.itemDelete): () => deleteWithUndo(context, ref, item)},
        child: StickerBox(
          shadow: 1,
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          onTap: () => context.push(Routes.item(item.listId, item.id!)),
          child: Row(
            children: [
              // Case « acheté » : cocher un article sans passer par le mode courses.
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 4),
                child: IconButton(
                  key: Key('bought-${item.id}'),
                  tooltip: bought ? t.itemBackToPending : t.itemMarkBought,
                  isSelected: bought,
                  iconSize: 30,
                  onPressed: () => ref
                      .read(listsRepositoryProvider)
                      .setItemStatus(item.id!, bought ? ItemStatus.pending : ItemStatus.found),
                  icon: const Icon(Icons.radio_button_unchecked_rounded, color: AppColors.muted),
                  selectedIcon: const Icon(Icons.check_circle_rounded, color: AppColors.green),
                ),
              ),
              if (p.imageUrl != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: ProductImage(url: p.imageUrl, size: 48, radius: 10),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: bought ? TextDecoration.lineThrough : null,
                        color: bought ? AppColors.muted : null,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    if (substitution != null && substitution!.status != SubstitutionStatus.refused)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: InkWell(
                          key: Key('subPill-${item.id}'),
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => context.push(Routes.substitution(item.listId, substitution!.id)),
                          child: SubstitutionPill(substitution: substitution!, forRequester: true),
                        ),
                      ),
                  ],
                ),
              ),
              if (item.photoPath != null)
                const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.photo_outlined)),
              _QuantityBubble(quantity: formatQuantity(item.quantity), unit: t.unit(item.unit)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Supprime l'article, avec « رجّع » pendant quelques secondes.
void deleteWithUndo(BuildContext context, WidgetRef ref, ListItem item) {
  final t = AppLocalizations.of(context);
  final repo = ref.read(listsRepositoryProvider);
  final householdId = ref.read(householdIdProvider).value;
  repo.deleteItem(item.id!);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      key: const Key('itemDeletedSnack'),
      content: Text(t.itemDeleted(item.label)),
      action: householdId == null
          ? null
          : SnackBarAction(
              label: t.undo,
              onPressed: () => repo.saveItem(item.asNew(), householdId: householdId),
            ),
    ),
  );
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
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            quantity,
            style: TextStyle(
              fontFamily: AppTheme.font,
              fontWeight: FontWeight.w700,
              fontSize: 17,
              height: 1.3,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontFamily: AppTheme.font,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              height: 1.1,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
