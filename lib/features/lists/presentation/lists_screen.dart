import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/gen/app_localizations.dart';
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
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _NewListDialog(),
    );
    if (title == null) return;
    final householdId = ref.read(householdIdProvider).value;
    if (householdId == null) return;
    try {
      final list = await ref.read(listsRepositoryProvider).createList(householdId, title);
      if (context.mounted) context.push(Routes.list(list.id));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.authErrorGeneric)));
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
                separatorBuilder: (_, _) => const SizedBox(height: 16),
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
      ListStatus.done => const Color(0xFFDADADA),
    };

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.index});
  final ShoppingList list;
  final int index;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = AppColors.categoryPalette[index % AppColors.categoryPalette.length];
    return StickerBox(
      onTap: () => context.push(Routes.list(list.id)),
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: ShapeDecoration(
            color: accent,
            shape: const CircleBorder(side: BorderSide(color: AppColors.ink, width: 2)),
          ),
          child: const Icon(Icons.shopping_basket_rounded, color: AppColors.ink, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(list.title, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Pill(label: t.listStatus(list.status), color: listStatusColor(list.status)),
          ]),
        ),
        const Icon(Icons.chevron_left_rounded, size: 30),
      ]),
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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const BrandLogo(size: 150),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ]),
      ),
    );
  }
}

class _NewListDialog extends StatefulWidget {
  const _NewListDialog();

  @override
  State<_NewListDialog> createState() => _NewListDialogState();
}

class _NewListDialogState extends State<_NewListDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();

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
      title: Text(t.newListTitle),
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
        FilledButton(key: const Key('createList'), onPressed: _submit, child: Text(t.create)),
      ],
    );
  }
}
