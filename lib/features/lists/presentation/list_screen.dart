import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/lists_providers.dart';
import '../domain/models.dart';
import 'labels.dart';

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
          if (items.isEmpty) return Center(child: Text(t.listEmptyItems));
          final groups = groupByCategory(items, categories);
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final (cat, catItems) in groups) ...[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
                  child: Text(cat?.nameAr ?? t.uncategorized,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary)),
                ),
                for (final item in catItems) _ItemTile(item: item),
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
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) {
        ref.read(listsRepositoryProvider).deleteItem(item.id!);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.itemDeleted(item.label))));
      },
      child: ListTile(
        leading: item.photoPath != null ? const Icon(Icons.photo_outlined) : null,
        title: Text(item.label),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: Text(
          '${formatQuantity(item.quantity)} ${t.unit(item.unit)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        onTap: () => context.push(Routes.item(item.listId, item.id!)),
      ),
    );
  }
}
