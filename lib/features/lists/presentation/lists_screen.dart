import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/application/account_providers.dart';
import '../../households/application/household_providers.dart';
import '../application/lists_providers.dart';
import '../domain/models.dart';
import 'labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sticker.dart';

/// Listes du foyer avec leur statut, en temps réel.
class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  Future<void> _newList(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final title = await showDialog<String>(context: context, builder: (_) => const _NewListDialog());
    if (title == null) return;
    final householdId = ref.read(householdIdProvider).value;
    if (householdId == null) return;
    try {
      final list = await ref.read(listsRepositoryProvider).createList(householdId, title);
      if (context.mounted) context.push(Routes.list(list.id));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.createListError)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.listsTitle),
        actions: [
          // Tant que le conjoint n'a pas rejoint, l'invitation se voit en toutes lettres.
          if ((ref.watch(membersProvider).value?.length ?? 2) < 2)
            TextButton.icon(
              key: const Key('inviteShort'),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(t.inviteShort),
              onPressed: () => context.push(Routes.invite),
            )
          else
            IconButton(
              icon: const Icon(Icons.person_add_alt_1_outlined),
              tooltip: t.inviteAction,
              onPressed: () => context.push(Routes.invite),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: t.settingsTitle,
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: AsyncView<List<ShoppingList>>(
        value: ref.watch(householdListsProvider),
        onRetry: () => ref.invalidate(householdListsProvider),
        data: (lists) => lists.isEmpty
            ? EmptyState(title: t.listsEmpty, subtitle: t.listsEmptyHint)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                itemCount: lists.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _ListCard(list: lists[i], index: i),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newList'),
        onPressed: () => _newList(context, ref),
        icon: const Icon(Icons.add),
        label: Text(t.newList),
      ),
    );
  }
}

Color listStatusColor(ListStatus s) => switch (s) {
  ListStatus.draft => AppColors.straw,
  ListStatus.sent => AppColors.sky,
  ListStatus.shopping => AppColors.green,
  ListStatus.done => AppColors.muted,
};

/// Menu d'une liste (renommer, supprimer), depuis la liste des listes ou depuis la liste ouverte.
/// Renvoie true si la liste a été supprimée.
Future<bool> showListMenu(BuildContext context, WidgetRef ref, ShoppingList list) async {
  final t = AppLocalizations.of(context);
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('renameList'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(t.listRename),
            onTap: () => Navigator.pop(ctx, 'rename'),
          ),
          ListTile(
            key: const Key('deleteList'),
            leading: const Icon(Icons.delete_outline, color: AppColors.coralDark),
            title: Text(t.listDelete, style: const TextStyle(color: AppColors.coralDark)),
            onTap: () => Navigator.pop(ctx, 'delete'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || choice == null) return false;
  final repo = ref.read(listsRepositoryProvider);
  if (choice == 'rename') {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _NewListDialog(initial: list.title),
    );
    if (title != null && title != list.title) await repo.renameList(list.id, title);
    return false;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.listDeleteConfirmTitle(list.title)),
      content: Text(t.listDeleteConfirmBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
        FilledButton(
          key: const Key('confirmDeleteList'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.coralDark),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(t.delete),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  await repo.deleteList(list.id);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.listDeleted)));
  }
  return true;
}

class _ListCard extends ConsumerWidget {
  const _ListCard({required this.list, required this.index});
  final ShoppingList list;
  final int index;

  Future<void> _menu(BuildContext context, WidgetRef ref) => showListMenu(context, ref, list);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = AppColors.categoryPalette[index % AppColors.categoryPalette.length];
    return StickerBox(
      onTap: () => context.push(Routes.list(list.id)),
      onLongPress: () => _menu(context, ref),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.shopping_basket_rounded, color: accent, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  list.title,
                  semanticsLabel: '${list.title}${t.listSeparator}${t.listStatus(list.status)}',
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                ExcludeSemantics(
                  child: Pill(label: t.listStatus(list.status), color: listStatusColor(list.status)),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('listMenu_${list.id}'),
            tooltip: t.listMenu,
            icon: Icon(Icons.more_vert_rounded, color: theme.colorScheme.onSurfaceVariant),
            onPressed: () => _menu(context, ref),
          ),
        ],
      ),
    );
  }
}

/// État vide illustré par la koffa.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(size: 150),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NewListDialog extends StatefulWidget {
  const _NewListDialog({this.initial});

  /// Titre actuel quand on renomme une liste.
  final String? initial;

  @override
  State<_NewListDialog> createState() => _NewListDialogState();
}

class _NewListDialogState extends State<_NewListDialog> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) Navigator.pop(context, _title.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.initial == null ? t.newListTitle : t.listRename),
      content: Form(
        key: _form,
        child: TextFormField(
          key: const Key('listTitle'),
          controller: _title,
          autofocus: true,
          decoration: InputDecoration(labelText: t.listTitleLabel, hintText: t.listTitleHint),
          validator: (v) => (v ?? '').trim().isEmpty ? t.fieldRequired : null,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          key: const Key('createList'),
          onPressed: _submit,
          child: Text(widget.initial == null ? t.create : t.save),
        ),
      ],
    );
  }
}
