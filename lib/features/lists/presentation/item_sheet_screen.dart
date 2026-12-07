import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../households/application/household_providers.dart';
import '../application/lists_providers.dart';
import '../../products/presentation/product_widgets.dart';
import '../domain/item_draft.dart';
import '../domain/models.dart';
import 'labels.dart';

/// Accepte « 1,5 » comme « 1.5 ».
num? parseDecimal(String? raw) {
  final s = (raw ?? '').trim().replaceAll(',', '.');
  return s.isEmpty ? null : num.tryParse(s);
}

/// Fiche article (F03) : création ou modification.
class ItemSheetScreen extends ConsumerStatefulWidget {
  const ItemSheetScreen({super.key, required this.listId, this.itemId, this.draft});
  final String listId;
  final String? itemId;

  /// Pré-remplissage d'un nouvel article (scan, proposition choisie, saisie rapide).
  final ItemDraft? draft;

  @override
  ConsumerState<ItemSheetScreen> createState() => _ItemSheetScreenState();
}

class _ItemSheetScreenState extends ConsumerState<ItemSheetScreen> {
  final _form = GlobalKey<FormState>();
  final _label = TextEditingController();
  final _brand = TextEditingController();
  final _variant = TextEditingController();
  final _size = TextEditingController();
  final _sizeUnit = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _criteria = TextEditingController();
  final _note = TextEditingController();
  final _maxPrice = TextEditingController();

  ItemUnit _unit = ItemUnit.piece;
  SubstitutionRule _rule = SubstitutionRule.none;
  String? _categoryId;
  String? _photoPath;
  ProductDetails _product = const ProductDetails();
  bool _unitGuessed = false;
  ListItem? _original;
  bool _loaded = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_label, _brand, _variant, _size, _sizeUnit, _quantity, _criteria, _note, _maxPrice]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(List<ListItem> items, List<Category> categories) {
    if (_loaded) return;
    _loaded = true;
    final item = widget.itemId == null ? null : items.where((i) => i.id == widget.itemId).firstOrNull;
    if (item == null) {
      _categoryId = categories.where((c) => c.slug == Category.fallbackSlug).firstOrNull?.id ??
          categories.firstOrNull?.id;
      final draft = widget.draft;
      if (draft != null) {
        _label.text = draft.label;
        _quantity.text = formatQuantity(draft.quantity);
        _unit = draft.unit;
        _unitGuessed = draft.unitGuessed;
        _fillProduct(draft.product);
      }
      return;
    }
    _original = item;
    _label.text = item.label;
    _fillProduct(item.product);
    _quantity.text = formatQuantity(item.quantity);
    _criteria.text = item.criteria ?? '';
    _note.text = item.note ?? '';
    _maxPrice.text = item.maxPrice == null ? '' : formatQuantity(item.maxPrice!);
    _unit = item.unit;
    _rule = item.substitutionRule;
    _categoryId = item.categoryId;
    _photoPath = item.photoPath;
  }

  void _fillProduct(ProductDetails p) {
    _product = p;
    _brand.text = p.brand ?? '';
    _variant.text = p.variant ?? '';
    _size.text = p.sizeValue == null ? '' : formatQuantity(p.sizeValue!);
    _sizeUnit.text = p.sizeUnit ?? '';
  }

  /// Produit à enregistrer : la fiche trouvée telle quelle, ou une copie manuelle si
  /// l'utilisateur a changé la marque, la variante ou le format.
  ProductDetails _productToSave() {
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final fields = ProductDetails(
      brand: text(_brand),
      variant: text(_variant),
      sizeValue: parseDecimal(_size.text),
      sizeUnit: text(_sizeUnit),
    );
    final p = _product;
    if (p.isLookedUp && p.id != null && p.sameDetailsAs(fields)) return p;
    return ProductDetails(
      id: p.isLookedUp ? null : p.id,
      brand: fields.brand,
      variant: fields.variant,
      sizeValue: fields.sizeValue,
      sizeUnit: fields.sizeUnit,
      imageUrl: p.imageUrl,
      source: 'manual',
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final t = AppLocalizations.of(context);
    final householdId = ref.read(householdIdProvider).value;
    if (householdId == null) return;
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 80);
    if (file == null) return;
    setState(() => _busy = true);
    try {
      final path = await ref.read(listsRepositoryProvider).uploadPhoto(householdId, await file.readAsBytes());
      setState(() => _photoPath = path);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.authErrorGeneric)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final householdId = ref.read(householdIdProvider).value;
    if (householdId == null) return;
    final item = ListItem(
      id: _original?.id,
      listId: widget.listId,
      label: _label.text.trim(),
      categoryId: _categoryId,
      quantity: parseDecimal(_quantity.text)!,
      unit: _unit,
      criteria: _criteria.text,
      note: _note.text,
      photoPath: _photoPath,
      maxPrice: parseDecimal(_maxPrice.text),
      substitutionRule: _rule,
      status: _original?.status ?? ItemStatus.pending,
      position: _original?.position ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      product: _productToSave(),
    );
    setState(() => _busy = true);
    try {
      await ref.read(listsRepositoryProvider).saveItem(item, householdId: householdId);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.authErrorGeneric)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = ref.watch(listItemsProvider(widget.listId));
    final categories = ref.watch(categoriesProvider);
    if (!items.hasValue || !categories.hasValue) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    _load(items.value!, categories.value!);

    String? positive(String? v, {bool required = false}) {
      if ((v ?? '').trim().isEmpty) return required ? t.fieldRequired : null;
      final n = parseDecimal(v);
      return (n == null || n <= 0) ? t.numberInvalid : null;
    }

    final decimalKeyboard = const TextInputType.numberWithOptions(decimal: true);
    final decimalFilter = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    Widget section(String title, Color color) => Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 14),
          child: Row(children: [
            Container(width: 4, height: 18, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 10),
            Text(title, style: theme.textTheme.titleMedium),
          ]),
        );
    const gap = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.itemId == null ? t.itemSheetNew : t.itemSheetEdit),
        actions: [
          TextButton(key: const Key('saveItem'), onPressed: _busy ? null : _save, child: Text(t.save)),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
          children: [
            if (_product.isLookedUp || _product.imageUrl != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ProductHeader(key: const Key('productHeader'), product: _product),
              ),
            TextFormField(
              key: const Key('itemLabel'),
              controller: _label,
              autofocus: widget.itemId == null,
              decoration: InputDecoration(labelText: t.itemLabel, hintText: t.itemLabelHint),
              validator: (v) => (v ?? '').trim().isEmpty ? t.fieldRequired : null,
            ),
            gap,
            Row(children: [
              Expanded(
                child: TextFormField(
                  key: const Key('itemQuantity'),
                  controller: _quantity,
                  keyboardType: decimalKeyboard,
                  inputFormatters: decimalFilter,
                  decoration: InputDecoration(labelText: t.itemQuantity),
                  validator: (v) => positive(v, required: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<ItemUnit>(
                  key: const Key('itemUnit'),
                  initialValue: _unit,
                  decoration: InputDecoration(
                    labelText: t.itemUnit,
                    helperText: _unitGuessed ? t.unitToConfirm : null,
                    helperStyle: const TextStyle(color: AppColors.carrot),
                  ),
                  items: [for (final u in ItemUnit.values) DropdownMenuItem(value: u, child: Text(t.unit(u)))],
                  onChanged: (u) => setState(() {
                    _unit = u ?? _unit;
                    _unitGuessed = false;
                  }),
                ),
              ),
            ]),
            gap,
            DropdownButtonFormField<String>(
              key: const Key('itemCategory'),
              initialValue: _categoryId,
              decoration: InputDecoration(labelText: t.itemCategory),
              items: [
                for (final c in categories.value!) DropdownMenuItem(value: c.id, child: Text(c.nameAr)),
              ],
              onChanged: (id) => setState(() => _categoryId = id),
              validator: (v) => v == null ? t.fieldRequired : null,
            ),
            section(t.itemSectionProduct, AppColors.coral),
            TextFormField(controller: _brand, decoration: InputDecoration(labelText: t.itemBrand)),
            gap,
            TextFormField(
              controller: _variant,
              decoration: InputDecoration(labelText: t.itemVariant, hintText: t.itemVariantHint),
            ),
            gap,
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _size,
                  keyboardType: decimalKeyboard,
                  inputFormatters: decimalFilter,
                  decoration: InputDecoration(labelText: t.itemSize, hintText: t.itemSizeHint),
                  validator: positive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _sizeUnit,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: t.itemSizeUnit, hintText: t.itemSizeUnitHint),
                ),
              ),
            ]),
            gap,
            _PhotoField(
              path: _photoPath,
              busy: _busy,
              onPick: _pickPhoto,
              onRemove: () => setState(() => _photoPath = null),
            ),
            section(t.itemSectionDetails, AppColors.straw),
            TextFormField(
              controller: _criteria,
              maxLines: 2,
              decoration: InputDecoration(labelText: t.itemCriteria, hintText: t.itemCriteriaHint),
            ),
            gap,
            TextFormField(
              key: const Key('itemMaxPrice'),
              controller: _maxPrice,
              keyboardType: decimalKeyboard,
              inputFormatters: decimalFilter,
              decoration: InputDecoration(labelText: t.itemMaxPrice),
              validator: positive,
            ),
            gap,
            Text(t.itemSubstitution, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            SegmentedButton<SubstitutionRule>(
              segments: [
                for (final r in SubstitutionRule.values)
                  ButtonSegment(value: r, label: Text(t.substitution(r), textAlign: TextAlign.center)),
              ],
              selected: {_rule},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _rule = s.first),
            ),
            gap,
            TextFormField(controller: _note, maxLines: 3, decoration: InputDecoration(labelText: t.itemNote)),
          ],
        ),
      ),
    );
  }
}

class _PhotoField extends ConsumerWidget {
  const _PhotoField({required this.path, required this.busy, required this.onPick, required this.onRemove});
  final String? path;
  final bool busy;
  final void Function(ImageSource) onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final buttons = Row(children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: busy ? null : () => onPick(ImageSource.camera),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(t.itemPhotoCamera),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: busy ? null : () => onPick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(t.itemPhotoGallery),
        ),
      ),
    ]);
    if (path == null) return buttons;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FutureBuilder<String>(
          future: ref.read(listsRepositoryProvider).photoUrl(path!),
          builder: (_, snap) => snap.hasData
              ? Image.network(snap.data!, height: 180, width: double.infinity, fit: BoxFit.cover)
              : const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
        ),
      ),
      const SizedBox(height: 8),
      buttons,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(onPressed: onRemove, icon: const Icon(Icons.close), label: Text(t.itemPhotoRemove)),
      ),
    ]);
  }
}
