import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// Affiche chargement, erreur (avec bouton « عاود ») ou contenu.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data, this.onRetry});

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return switch (value) {
      AsyncData(:final value) => data(value),
      AsyncError() => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t.loadError, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: Text(t.retry)),
          ]),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
