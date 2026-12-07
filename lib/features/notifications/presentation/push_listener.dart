import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/application/auth_providers.dart';
import '../application/push_providers.dart';
import '../data/push_service.dart';

/// Branche les notifications sur l'application : enregistre le jeton à la
/// connexion, affiche celles reçues pendant l'utilisation, et ouvre le bon
/// écran quand on en touche une (F10).
class PushListener extends ConsumerStatefulWidget {
  const PushListener({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  final _subs = <StreamSubscription<PushNotice>>[];

  @override
  void initState() {
    super.initState();
    final service = ref.read(pushServiceProvider);
    if (!service.available) return;
    _subs
      ..add(service.foreground.listen(_show))
      ..add(service.opened.listen(_open));
    service.initial().then((n) {
      if (n != null && mounted) _open(n);
    });
    ref.listenManual(authStateProvider, (prev, next) {
      if (prev?.value?.id != next.value?.id) ref.read(pushRegistrationProvider).sync();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(pushRegistrationProvider).sync());
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  void _open(PushNotice n) => ref.read(routerProvider).push(routeForNotice(n));

  void _show(PushNotice n) {
    final t = AppLocalizations.of(context);
    final text = [n.title, n.body].whereType<String>().join('\n');
    if (text.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      key: const Key('pushSnack'),
      content: Text(text),
      duration: const Duration(seconds: 6),
      action: SnackBarAction(label: t.pushOpen, onPressed: () => _open(n)),
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
