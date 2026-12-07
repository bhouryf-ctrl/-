import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/lists/application/lists_providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../theme/app_theme.dart';

/// Petit bandeau en bas de l'écran tant qu'il n'y a pas de réseau : tout reste
/// utilisable, les modifications partent au retour de la connexion.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(syncStateProvider).value;
    final offline = state != null && !state.online;
    if (!offline) return child;
    final t = AppLocalizations.of(context);
    final text = [t.offlineBanner, if (state.pending > 0) t.offlinePending(state.pending)].join(' · ');
    return Column(children: [
      Expanded(child: child),
      Material(
        key: const Key('offlineBanner'),
        color: AppColors.ink,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              const Icon(Icons.cloud_off_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text, style: const TextStyle(color: Colors.white, fontFamily: AppTheme.font, fontSize: 13)),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }
}
