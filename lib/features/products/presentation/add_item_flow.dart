import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../households/application/household_providers.dart';
import '../../lists/application/lists_providers.dart';
import '../../lists/domain/item_draft.dart';
import '../../lists/domain/item_text_parser.dart';
import '../../lists/domain/models.dart';
import '../application/product_providers.dart';
import '../data/product_lookup_repository.dart';
import 'product_widgets.dart';

/// Recherche à lancer sur l'écran des propositions.
class LookupRequest {
  const LookupRequest(this.query, {this.draft = const ItemDraft()});
  final LookupQuery query;

  /// Quantité et unité déjà connues (saisie rapide).
  final ItemDraft draft;
}

enum _Choice { favorites, voice, name, scan, link, photo, form }

/// Ajouts qui ont besoin d'internet (recherche, voix, lecture de photo).
const _needsNetwork = {_Choice.voice, _Choice.name, _Choice.link, _Choice.photo};

/// Ouvre le choix « comment ajouter » puis enchaîne l'action choisie (F04, F05, F16).
Future<void> startAddItem(BuildContext context, WidgetRef ref, String listId) async {
  final result = await showModalBottomSheet<(_Choice, String)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddItemSheet(listId: listId),
  );
  if (result == null || !context.mounted) return;
  final (choice, text) = result;
  if (_needsNetwork.contains(choice) && !ref.read(onlineProvider)) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).offlineUnavailable)));
    return;
  }
  switch (choice) {
    case _Choice.favorites:
      context.push(Routes.favorites(listId));
    case _Choice.form:
      context.push(Routes.newItem(listId));
    case _Choice.voice:
      context.push(Routes.voice(listId));
    case _Choice.name:
      final parsed = parseItemText(text);
      context.push(
        Routes.lookup(listId),
        extra: LookupRequest(
          NameQuery(parsed.label),
          draft: ItemDraft(
            label: parsed.label,
            quantity: parsed.quantity,
            unit: parsed.unit,
            unitGuessed: parsed.unitGuessed,
          ),
        ),
      );
    case _Choice.link:
      final url = await _askLink(context);
      if (url != null && context.mounted) {
        context.push(Routes.lookup(listId), extra: LookupRequest(LinkQuery(url)));
      }
    case _Choice.photo:
      final file = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1280, imageQuality: 80);
      if (file == null || !context.mounted) return;
      final bytes = await file.readAsBytes();
      if (context.mounted) context.push(Routes.lookup(listId), extra: LookupRequest(PhotoQuery(bytes)));
    case _Choice.scan:
      await _scan(context, ref, listId);
  }
}

Future<void> _scan(BuildContext context, WidgetRef ref, String listId) async {
  final t = AppLocalizations.of(context);
  final code = await ref.read(barcodeScannerProvider)(context);
  if (code == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  ItemDraft draft;
  try {
    // Produit déjà connu du foyer : pas besoin d'internet.
    final known = await ref.read(listsRepositoryProvider).productByBarcode(code);
    final product = known ??
        (ref.read(onlineProvider)
            ? await ref.read(productLookupRepositoryProvider).byBarcode(code)
            : throw const _Offline());
    draft = ItemDraft(label: product.name ?? '', product: product);
  } catch (e) {
    messenger.showSnackBar(SnackBar(
      content: Text(switch (e) {
        _Offline() => t.offlineUnavailable,
        LookupFailure(kind: LookupFailureKind.notFound) => t.lookupNotFoundBarcode,
        _ => lookupFailureText(t, e),
      }),
    ));
    draft = const ItemDraft();
  } finally {
    navigator.pop();
  }
  if (context.mounted) context.push(Routes.newItem(listId), extra: draft);
}

class _Offline implements Exception {
  const _Offline();
}

Future<String?> _askLink(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _LinkDialog());

class _LinkDialog extends StatefulWidget {
  const _LinkDialog();

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.linkDialogTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('linkField'),
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(hintText: t.linkHint),
          validator: (v) {
            final uri = Uri.tryParse((v ?? '').trim());
            final ok = uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
            return ok ? null : t.linkInvalid;
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
        FilledButton(
          key: const Key('linkSearch'),
          onPressed: () {
            if (_formKey.currentState!.validate()) Navigator.of(context).pop(_controller.text.trim());
          },
          child: Text(t.search),
        ),
      ],
    );
  }
}

class _AddItemSheet extends ConsumerStatefulWidget {
  const _AddItemSheet({required this.listId});
  final String listId;

  @override
  ConsumerState<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends ConsumerState<_AddItemSheet> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Saisie rapide (F16) : « 5 كعبات طماطم » ajoute 5 pièces de طماطم.
  Future<void> _quickAdd() async {
    final t = AppLocalizations.of(context);
    final parsed = parseItemText(_text.text);
    final householdId = ref.read(householdIdProvider).value;
    if (parsed.label.isEmpty || householdId == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final categories = await ref.read(categoriesProvider.future);
      await ref.read(listsRepositoryProvider).saveItem(
            ListItem(
              listId: widget.listId,
              label: parsed.label,
              quantity: parsed.quantity,
              unit: parsed.unit,
              categoryId: categories.where((c) => c.slug == Category.fallbackSlug).firstOrNull?.id,
              position: DateTime.now().millisecondsSinceEpoch ~/ 1000,
            ),
            householdId: householdId,
          );
      _text.clear();
      messenger.showSnackBar(SnackBar(content: Text(t.quickAdded(parsed.label))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.lookupError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void choose(_Choice c) => Navigator.of(context).pop((c, _text.text));
    final hasText = parseItemText(_text.text).label.isNotEmpty;

    Widget option(_Choice c, IconData icon, String label, Color color) => ListTile(
          key: Key('add-${c.name}'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Color.lerp(color, AppColors.ink, .25)),
          ),
          title: Text(label, style: theme.textTheme.titleSmall),
          onTap: () => choose(c),
        );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Text(t.addItemTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            key: const Key('quickAddField'),
            controller: _text,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _quickAdd(),
            decoration: InputDecoration(labelText: t.quickAddLabel, hintText: t.quickAddHint),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton(
                key: const Key('quickAddButton'),
                onPressed: hasText && !_busy ? _quickAdd : null,
                child: Text(t.quickAddButton),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                key: const Key('add-name'),
                onPressed: hasText && !_busy ? () => choose(_Choice.name) : null,
                child: Text(t.lookupByName, textAlign: TextAlign.center),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          const Divider(),
          option(_Choice.favorites, Icons.history_rounded, t.addFromFavorites, AppColors.green),
          option(_Choice.voice, Icons.mic_none, t.addByVoice, AppColors.plum),
          option(_Choice.scan, Icons.qr_code_scanner, t.addByScan, AppColors.green),
          option(_Choice.photo, Icons.photo_camera_outlined, t.addByPhoto, AppColors.coral),
          option(_Choice.link, Icons.link, t.addByLink, AppColors.sky),
          option(_Choice.form, Icons.edit_note, t.addByForm, AppColors.straw),
        ]),
      ),
    );
  }
}
