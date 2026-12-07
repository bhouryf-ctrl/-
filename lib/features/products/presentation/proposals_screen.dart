import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../lists/domain/item_draft.dart';
import '../../lists/domain/models.dart';
import '../application/product_providers.dart';
import '../data/product_lookup_repository.dart';
import 'add_item_flow.dart';
import 'product_widgets.dart';

/// Propositions de lookup-product : le demandeur choisit la bonne ou en demande d'autres (F05).
class ProposalsScreen extends ConsumerStatefulWidget {
  const ProposalsScreen({super.key, required this.listId, required this.request});
  final String listId;
  final LookupRequest request;

  @override
  ConsumerState<ProposalsScreen> createState() => _ProposalsScreenState();
}

class _ProposalsScreenState extends ConsumerState<ProposalsScreen> {
  final _seen = <ProductDetails>[];
  List<ProductDetails> _proposals = const [];
  Object? _error;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final found = await ref.read(productLookupRepositoryProvider).propose(widget.request.query, exclude: _seen);
      if (!mounted) return;
      setState(() {
        _proposals = found;
        _seen.addAll(found);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _proposals = const [];
        _loading = false;
      });
    }
  }

  Future<void> _pick(ProductDetails proposal) async {
    final t = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final saved = await ref.read(productLookupRepositoryProvider).save(proposal);
      if (!mounted) return;
      final d = widget.request.draft;
      context.pushReplacement(
        Routes.newItem(widget.listId),
        extra: ItemDraft(
          label: saved.name ?? d.label,
          quantity: d.quantity,
          unit: d.unit,
          unitGuessed: d.unitGuessed,
          product: saved,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lookupFailureText(t, e))));
    }
  }

  void _manual() {
    final query = widget.request.query;
    final d = widget.request.draft;
    context.pushReplacement(
      Routes.newItem(widget.listId),
      extra: ItemDraft(
        label: query is NameQuery ? query.text : d.label,
        quantity: d.quantity,
        unit: d.unit,
        unitGuessed: d.unitGuessed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final Widget body;
    if (_loading) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(t.proposalsLoading, style: theme.textTheme.bodyLarge),
        ]),
      );
    } else {
      final empty = _proposals.isEmpty;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (empty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                _error == null ? t.proposalsNone : lookupFailureText(t, _error!),
                key: const Key('proposalsMessage'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
          for (final p in _proposals)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ProposalCard(product: p, enabled: !_saving, onPick: () => _pick(p)),
            ),
          const SizedBox(height: 8),
          if (_error == null)
            OutlinedButton.icon(
              key: const Key('proposalsMore'),
              onPressed: _saving ? null : _load,
              icon: const Icon(Icons.refresh),
              label: Text(t.proposalsMore),
            ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('proposalsManual'),
            onPressed: _saving ? null : _manual,
            child: Text(t.proposalsManual),
          ),
        ],
      );
    }
    return Scaffold(appBar: AppBar(title: Text(t.proposalsTitle)), body: body);
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.product, required this.enabled, required this.onPick});
  final ProductDetails product;
  final bool enabled;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = productDetailsLine(product);
    return StickerBox(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        ProductImage(url: product.imageUrl, size: 76, radius: 14),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name ?? '', style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (details.isNotEmpty) Text(details, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            FilledButton(
              key: Key('pick-${product.describe()}'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: enabled ? onPick : null,
              child: Text(t.proposalPick),
            ),
          ]),
        ),
      ]),
    );
  }
}
