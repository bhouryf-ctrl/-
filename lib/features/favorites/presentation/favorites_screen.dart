import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../households/application/household_providers.dart';
import '../../lists/application/lists_providers.dart';
import '../../lists/domain/models.dart';
import '../../lists/presentation/labels.dart';
import '../../lists/presentation/lists_screen.dart' show EmptyState;
import '../../products/presentation/product_widgets.dart';
import '../application/favorites_providers.dart';
import '../domain/favorites.dart';

/// « اللي نشريو ديما » : ce qui a déjà été acheté, à remettre dans la liste
/// d'un seul toucher (F12). Glisser une ligne la retire des favoris.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key, required this.listId});
  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final inList = {
      for (final i in ref.watch(listItemsProvider(listId)).value ?? const <ListItem>[]) favoriteKey(i),
    };

    Future<void> add(Favorite f) async {
      final householdId = ref.read(householdIdProvider).value;
      if (householdId == null) return;
      await ref.read(listsRepositoryProvider).saveItem(
            copyForList(f.item, listId, position: DateTime.now().millisecondsSinceEpoch ~/ 1000),
            householdId: householdId,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(t.favoriteAdded(f.item.label))));
      }
    }

    Future<void> hide(Favorite f) async {
      final hidden = ref.read(hiddenFavoritesProvider.notifier);
      await hidden.hide(f.key);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(t.favoriteRemoved(f.item.label)),
            action: SnackBarAction(label: t.undo, onPressed: () => hidden.show(f.key)),
          ));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.favoritesTitle)),
      body: AsyncView<List<Favorite>>(
        value: ref.watch(favoritesProvider),
        onRetry: () => ref.invalidate(favoritesProvider),
        data: (favorites) {
          if (favorites.isEmpty) return EmptyState(title: t.favoritesEmpty, subtitle: t.favoritesEmptyHint);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              for (final f in favorites)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey('fav-${f.key}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      decoration: BoxDecoration(color: AppColors.muted, borderRadius: BorderRadius.circular(20)),
                      alignment: AlignmentDirectional.centerEnd,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: const Icon(Icons.visibility_off_outlined, color: Colors.white),
                    ),
                    onDismissed: (_) => hide(f),
                    child: _FavoriteTile(favorite: f, inList: inList.contains(f.key), onAdd: () => add(f)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.favorite, required this.inList, required this.onAdd});
  final Favorite favorite;
  final bool inList;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final item = favorite.item;
    final details = productDetailsLine(item.product);
    return StickerBox(
      key: Key('fav-${item.label}'),
      shadow: 1,
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      onTap: inList ? null : onAdd,
      child: Row(children: [
        ProductImage(url: item.product.imageUrl, size: 48, radius: 10),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.label, style: theme.textTheme.titleMedium),
            Text(
              [if (details.isNotEmpty) details, '${formatQuantity(item.quantity)} ${t.unit(item.unit)}'].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            Text(t.favoriteTimes(favorite.count),
                style: theme.textTheme.labelSmall?.copyWith(color: AppColors.muted)),
          ]),
        ),
        inList
            ? Pill(label: t.favoriteInList, color: AppColors.green, icon: Icons.check_rounded)
            : IconButton.filled(
                key: Key('favAdd-${item.label}'),
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
              ),
      ]),
    );
  }
}
