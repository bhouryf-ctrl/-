import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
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
import '../../products/application/product_providers.dart';
import '../../products/presentation/product_widgets.dart';
import '../../households/application/household_providers.dart';
import '../../substitutions/application/substitution_providers.dart';
import '../../substitutions/data/substitutions_repository.dart';
import '../../substitutions/domain/substitution.dart';
import '../../substitutions/presentation/substitution_widgets.dart';
import '../application/shopping_providers.dart';
import '../domain/verdict.dart';
import 'verdict_page.dart';

/// Mode courses (F11) : articles par catégorie, gros boutons, unité bien visible,
/// compteur des restants, scan de vérification, écran maintenu allumé.
class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key, required this.listId});
  final String listId;

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  late final ScreenAwake _awake;

  @override
  void initState() {
    super.initState();
    _awake = ref.read(screenAwakeProvider);
    _awake.keepOn(true);
  }

  @override
  void dispose() {
    _awake.keepOn(false);
    super.dispose();
  }

  Future<void> _finish(List<ListItem> items) async {
    final t = AppLocalizations.of(context);
    final remaining = items.where((i) => i.status == ItemStatus.pending).length;
    if (remaining > 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t.shoppingFinishConfirmTitle),
          content: Text(t.shoppingFinishConfirmBody(remaining)),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
            FilledButton(
              key: const Key('confirmFinish'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(t.shoppingFinishConfirm),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    final repo = ref.read(listsRepositoryProvider);
    // Comme annoncé dans la boîte : les articles pas trouvés comptent « ما تلقاوش »,
    // sauf ceux dont un remplacement attend encore la réponse.
    final subs = ref.read(latestSubstitutionsProvider(widget.listId));
    for (final i in items) {
      if (i.status == ItemStatus.pending && i.id != null && !(subs[i.id]?.isPending ?? false)) {
        await repo.setItemStatus(i.id!, ItemStatus.missing);
      }
    }
    await repo.setListStatus(widget.listId, ListStatus.done);
    if (mounted) context.pushReplacement(Routes.recap(widget.listId));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final itemsValue = ref.watch(listItemsProvider(widget.listId));
    final items = itemsValue.value ?? const <ListItem>[];
    final remaining = items.where((i) => i.status == ItemStatus.pending).length;
    final subs = ref.watch(latestSubstitutionsProvider(widget.listId));

    return Scaffold(
      appBar: AppBar(
        title: Text(t.shoppingTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: Container(
                key: const Key('remaining'),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: remaining == 0 ? AppColors.greenTint : AppColors.straw.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t.shoppingRemaining(remaining),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
      body: AsyncView<List<ListItem>>(
        value: itemsValue,
        onRetry: () => ref.invalidate(listItemsProvider(widget.listId)),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(t.shoppingEmpty, style: Theme.of(context).textTheme.titleMedium));
          }
          final groups = groupByCategory(items, categories);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (remaining == 0)
                // Tout est trouvé : un petit moment de fête et le bouton pour finir.
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: StickerBox(
                    key: const Key('allDone'),
                    color: AppColors.greenTint,
                    shadow: 0,
                    child: Column(
                      children: [
                        const Text('🎉', style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 4),
                        Text(
                          t.shoppingAllDone,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.greenDark),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          key: const Key('finishShoppingBig'),
                          onPressed: () => _finish(items),
                          icon: const Icon(Icons.check_circle_rounded),
                          label: Text(t.shoppingFinish),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final (cat, catItems) in groups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 10),
                  child: Text(
                    cat == null ? t.uncategorized : t.categoryName(cat),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                // Les articles à chercher d'abord, ceux déjà traités en bas.
                for (final item in [
                  ...catItems.where((i) => i.status == ItemStatus.pending),
                  ...catItems.where((i) => i.status != ItemStatus.pending),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ShopTile(item: item, substitution: subs[item.id], onOpen: () => _openItem(item)),
                  ),
              ],
            ],
          );
        },
      ),
      // Barre fixe en bas, à portée du pouce : scanner, et finir les courses.
      bottomNavigationBar: Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 8,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: FilledButton.icon(
                    key: const Key('shopScan'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                    onPressed: () => runVerificationScan(context, ref, listId: widget.listId),
                    icon: const Icon(Icons.qr_code_scanner, size: 28),
                    label: Text(t.shoppingScan, style: const TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    key: const Key('finishShopping'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                    onPressed: () => _finish(items),
                    child: Text(t.shoppingFinishShort, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openItem(ListItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ItemDetailSheet(
        listId: widget.listId,
        itemId: item.id!,
        onScan: () => runVerificationScan(context, ref, listId: widget.listId, target: item),
      ),
    );
  }
}

/// Lance un scan de vérification, sur un article précis ou sur toute la liste (F06).
Future<void> runVerificationScan(
  BuildContext context,
  WidgetRef ref, {
  required String listId,
  ListItem? target,
}) async {
  final t = AppLocalizations.of(context);
  final navigator = Navigator.of(context);
  final repo = ref.read(listsRepositoryProvider);
  while (true) {
    if (!context.mounted) return;
    final code = await ref.read(barcodeScannerProvider)(context);
    if (code == null || !context.mounted) return;
    final items = ref.read(listItemsProvider(listId)).value ?? const <ListItem>[];

    // Réponse immédiate quand le code est celui d'un article de la liste.
    final local =
        items.where((i) => i.product.barcode == code).firstOrNull?.product ??
        await repo.productByBarcode(code).catchError((Object _) => null);
    if (!context.mounted) return;
    ProductDetails? scanned = local;
    // Sans réseau, la comparaison se fait sur les produits déjà connus (SPEC.md).
    if (local == null && ref.read(onlineProvider) && !(target != null && target.product.barcode == code)) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(t.verdictLookingUp)),
            ],
          ),
        ),
      );
      scanned = await resolveScannedProduct(code, items, ref.read(productLookupRepositoryProvider));
      navigator.pop();
    }

    final outcome = target != null
        ? ScanOutcome(verdictFor(target, code, scanned), target, scanned: scanned)
        : verdictForList(items, code, scanned);
    if (outcome.item?.id != null) {
      repo
          .recordScan(itemId: outcome.item!.id!, barcode: code, verdict: outcome.verdict.name)
          .catchError((Object _) {});
    }
    if (!context.mounted) return;
    final target0 = outcome.item;
    final canPropose =
        target0 != null &&
        target0.status == ItemStatus.pending &&
        scanned != null &&
        !(ref.read(latestSubstitutionsProvider(listId))[target0.id]?.isPending ?? false);
    final action = await navigator.push<VerdictAction>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => VerdictPage(outcome: outcome, canPropose: canPropose),
      ),
    );
    if ((action == VerdictAction.putInBasket || action == VerdictAction.takeAnyway) && outcome.item?.id != null) {
      await repo.setItemStatus(outcome.item!.id!, ItemStatus.found);
    }
    if (action == VerdictAction.propose && canPropose && context.mounted) {
      await sendProposal(
        context,
        ref,
        SubstitutionProposal(
          itemId: target0.id!,
          label: scanned.describe(),
          productId: scanned.id,
          brand: scanned.brand,
          photo: scanned.imageUrl,
        ),
      );
    }
    if (action != VerdictAction.rescan) return;
  }
}

/// Envoie une proposition de remplacement et le dit gentiment à l'acheteur.
Future<void> sendProposal(BuildContext context, WidgetRef ref, SubstitutionProposal p) async {
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (!ref.read(onlineProvider)) {
    messenger.showSnackBar(SnackBar(content: Text(t.offlineUnavailable)));
    return;
  }
  String text;
  try {
    await ref.read(substitutionsRepositoryProvider).propose(p);
    text = t.substitutionSent;
  } on SubstitutionFailure catch (e) {
    text = e.kind == SubstitutionFailureKind.alreadyPending ? t.substitutionWaiting : t.genericError;
  }
  messenger.showSnackBar(SnackBar(content: Text(text)));
}

/// Photo de référence de l'article : sa propre photo, sinon celle du produit.
class ItemPhoto extends ConsumerWidget {
  const ItemPhoto({super.key, required this.item, this.size = 64, this.radius = 14});
  final ListItem item;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = item.photoPath;
    if (path == null) return ProductImage(url: item.product.imageUrl, size: size, radius: radius);
    return FutureBuilder<String>(
      future: ref.read(listsRepositoryProvider).photoUrl(path),
      builder: (_, snap) => ProductImage(url: snap.data ?? item.product.imageUrl, size: size, radius: radius),
    );
  }
}

class _ShopTile extends ConsumerWidget {
  const _ShopTile({required this.item, required this.onOpen, this.substitution});
  final ListItem item;
  final Substitution? substitution;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = item.status != ItemStatus.pending;
    final found = item.status == ItemStatus.found || item.status == ItemStatus.substituted;
    final details = productDetailsLine(item.product);
    final hasPhoto = item.photoPath != null || item.product.imageUrl != null;

    // Lecteur d'écran : l'article est lu d'un seul coup.
    final spoken = [
      item.label,
      '${formatQuantity(item.quantity)} ${t.unit(item.unit)}',
      if (details.isNotEmpty) details,
      if ((item.criteria ?? '').isNotEmpty) item.criteria!,
      if (found) t.itemInBasket,
      if (item.status == ItemStatus.missing) t.itemStatusMissing,
    ].join(t.listSeparator);

    return StickerBox(
      key: Key('shop-${item.id}'),
      padding: const EdgeInsets.all(12),
      // Déjà traité : fond gris clair, mais le texte reste bien lisible.
      color: done ? AppColors.field : null,
      shadow: done ? 0 : 1,
      onTap: onOpen,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: spoken,
              button: true,
              excludeSemantics: true,
              child: Row(
                children: [
                  if (hasPhoto) ...[ItemPhoto(item: item), const SizedBox(width: 12)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: theme.textTheme.titleLarge?.copyWith(
                            decoration: found ? TextDecoration.lineThrough : null,
                            color: done ? AppColors.muted : null,
                          ),
                        ),
                        if (details.isNotEmpty) Text(details, style: theme.textTheme.bodyMedium),
                        if ((item.criteria ?? '').isNotEmpty)
                          Text(
                            item.criteria!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
                          ),
                        if (found)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Pill(
                              label: t.itemInBasket,
                              color: AppColors.green,
                              icon: Icons.shopping_basket_outlined,
                            ),
                          ),
                        if (item.status == ItemStatus.missing)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Pill(label: t.itemStatusMissing, color: AppColors.coral),
                          )
                        else if (substitution != null && substitution!.status != SubstitutionStatus.refused)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: SubstitutionPill(substitution: substitution!),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Quantité et unité en gros (F16).
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatQuantity(item.quantity),
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          fontWeight: FontWeight.w700,
                          fontSize: 28,
                          height: 1.1,
                          color: AppColors.greenDark,
                        ),
                      ),
                      Text(
                        t.unit(item.unit),
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                          color: AppColors.greenDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Gros bouton pour cocher à la main (F07).
          SizedBox(
            width: 56,
            height: 56,
            child: IconButton.filled(
              key: Key('check-${item.id}'),
              tooltip: found ? t.itemBackToPending : t.itemFound,
              style: IconButton.styleFrom(
                backgroundColor: found ? AppColors.green : AppColors.field,
                foregroundColor: found ? Colors.white : AppColors.muted,
              ),
              onPressed: () => ref
                  .read(listsRepositoryProvider)
                  .setItemStatus(item.id!, found ? ItemStatus.pending : ItemStatus.found),
              icon: const Icon(Icons.check_rounded, size: 32),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fiche de l'article en rayon : photo de référence, critères, et actions (F07).
class ItemDetailSheet extends ConsumerWidget {
  const ItemDetailSheet({super.key, required this.listId, required this.itemId, required this.onScan});
  final String listId;
  final String itemId;

  /// Scan de vérification de cet article, lancé depuis l'écran des courses.
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final item = ref.watch(listItemsProvider(listId)).value?.where((i) => i.id == itemId).firstOrNull;
    if (item == null) return const SizedBox(height: 200);
    final sub = ref.watch(latestSubstitutionsProvider(listId))[itemId];
    final waiting = sub?.isPending ?? false;
    final details = productDetailsLine(item.product);
    final repo = ref.read(listsRepositoryProvider);
    Future<void> set(ItemStatus s) async {
      await repo.setItemStatus(itemId, s);
      if (context.mounted) Navigator.of(context).pop();
    }

    Widget info(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: AppColors.muted)),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.photoPath != null || item.product.imageUrl != null)
              Center(child: ItemPhoto(item: item, size: 200, radius: 20)),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(item.label, style: theme.textTheme.headlineSmall)),
                Text(
                  '${formatQuantity(item.quantity)} ${t.unit(item.unit)}',
                  style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.greenDark),
                ),
              ],
            ),
            if (details.isNotEmpty) Text(details, style: theme.textTheme.titleMedium),
            if ((item.criteria ?? '').isNotEmpty) info(t.itemCriteria, item.criteria!),
            if (item.maxPrice != null) info(t.itemMaxPrice, formatQuantity(item.maxPrice!)),
            info(t.itemSubstitution, t.substitution(item.substitutionRule)),
            if ((item.note ?? '').isNotEmpty) info(t.itemNote, item.note!),
            const SizedBox(height: 20),
            if (item.product.barcode != null) ...[
              OutlinedButton.icon(
                key: const Key('detailScan'),
                onPressed: () {
                  Navigator.of(context).pop();
                  onScan();
                },
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(t.itemCheckByScan),
              ),
              const SizedBox(height: 10),
            ],
            if (sub != null && sub.status != SubstitutionStatus.refused) ...[
              Row(
                children: [
                  SubstitutionPill(substitution: sub),
                  const SizedBox(width: 8),
                  Expanded(child: Text(sub.label, style: theme.textTheme.bodyMedium)),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (item.status == ItemStatus.pending && !waiting) ...[
              OutlinedButton.icon(
                key: const Key('detailPropose'),
                onPressed: () async {
                  final messengerContext = Navigator.of(context).context;
                  final proposal = await showDialog<SubstitutionProposal>(
                    context: context,
                    builder: (_) => ProposeDialog(item: item),
                  );
                  if (proposal != null && messengerContext.mounted) {
                    if (context.mounted) Navigator.of(context).pop();
                    if (messengerContext.mounted) await sendProposal(messengerContext, ref, proposal);
                  }
                },
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(t.detailPropose),
              ),
              const SizedBox(height: 10),
            ],
            if (item.status == ItemStatus.pending) ...[
              FilledButton.icon(
                key: const Key('detailFound'),
                onPressed: () => set(ItemStatus.found),
                icon: const Icon(Icons.check_rounded),
                label: Text(t.itemFound),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('detailMissing'),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.coralDark),
                onPressed: () => set(ItemStatus.missing),
                child: Text(t.itemMissing),
              ),
            ] else
              OutlinedButton(
                key: const Key('detailPending'),
                onPressed: () => set(ItemStatus.pending),
                child: Text(t.itemBackToPending),
              ),
          ],
        ),
      ),
    );
  }
}

/// Proposition faite à la main depuis la fiche : un nom et, si on veut, une photo.
class ProposeDialog extends ConsumerStatefulWidget {
  const ProposeDialog({super.key, required this.item});
  final ListItem item;

  @override
  ConsumerState<ProposeDialog> createState() => _ProposeDialogState();
}

class _ProposeDialogState extends ConsumerState<ProposeDialog> {
  final _label = TextEditingController();
  String? _photo;
  bool _uploading = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1280, imageQuality: 80);
    if (file == null) return;
    final householdId = ref.read(householdIdProvider).value;
    if (householdId == null) return;
    setState(() => _uploading = true);
    try {
      final path = await ref.read(listsRepositoryProvider).uploadPhoto(householdId, await file.readAsBytes());
      if (mounted) setState(() => _photo = path);
    } catch (_) {
      // Sans photo, la proposition reste possible.
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ready = _label.text.trim().isNotEmpty && !_uploading;
    return AlertDialog(
      title: Text(t.proposeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.proposeHint(widget.item.label)),
          const SizedBox(height: 12),
          TextField(
            key: const Key('proposeLabel'),
            controller: _label,
            autofocus: true,
            decoration: InputDecoration(labelText: t.proposeLabel),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (_photo != null) ...[
                SubstitutionPhoto(photo: _photo, size: 56, radius: 10),
                const SizedBox(width: 10),
              ],
              TextButton.icon(
                key: const Key('proposePhoto'),
                onPressed: _uploading ? null : _takePhoto,
                icon: _uploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.photo_camera_outlined),
                label: Text(_photo == null ? t.proposeAddPhoto : t.proposeChangePhoto),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
        FilledButton(
          key: const Key('proposeSend'),
          onPressed: ready
              ? () =>
                    Navigator.of(context)
                        .pop(SubstitutionProposal(itemId: widget.item.id!, label: _label.text.trim(), photo: _photo))
              : null,
          child: Text(t.proposeSend),
        ),
      ],
    );
  }
}
