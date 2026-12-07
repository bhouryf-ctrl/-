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
            ? Center(child: Text(t.listsEmpty))
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: lists.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final l = lists[i];
                  return ListTile(
                    leading: const Icon(Icons.shopping_basket_outlined),
                    title: Text(l.title),
                    trailing: Chip(label: Text(t.listStatus(l.status))),
                    onTap: () => context.push(Routes.list(l.id)),
                  );
                },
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
