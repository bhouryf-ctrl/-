import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/router/app_router.dart';
import '../../auth/application/auth_providers.dart';
import '../data/push_service.dart';
import '../data/push_token_store.dart';

/// Remplacé dans main() par le service Firebase quand il est configuré.
final pushServiceProvider = Provider<PushService>((ref) => const UnavailablePushService());

final pushTokenStoreProvider = Provider<PushTokenStore>(
  (ref) => Env.isSupabaseConfigured ? SupabasePushTokenStore(Supabase.instance.client) : const NoPushTokenStore(),
);

/// Écran à ouvrir quand on touche une notification.
String routeForNotice(PushNotice n) => switch (n.kind) {
      PushKind.substitutionRequested when n.substitutionId != null =>
        Routes.substitution(n.listId, n.substitutionId!),
      PushKind.shoppingDone => Routes.recap(n.listId),
      _ => Routes.list(n.listId),
    };

/// Notifications activées sur ce téléphone (réglage local, activé par défaut).
class NotificationsEnabled extends Notifier<bool> {
  static const _key = 'notifications_on';

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getBool(_key);
      if (saved != null && saved != state) state = saved;
    } catch (_) {}
  }

  Future<void> set(bool on) async {
    state = on;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, on);
    } catch (_) {}
  }
}

final notificationsEnabledProvider = NotifierProvider<NotificationsEnabled, bool>(NotificationsEnabled.new);

/// Enregistre (ou retire) le jeton de l'appareil selon la connexion et le réglage.
class PushRegistration {
  PushRegistration(this._ref);
  final Ref _ref;
  StreamSubscription<String>? _refresh;

  /// Renvoie [PushPermission.denied] si le téléphone refuse les notifications.
  Future<PushPermission?> sync() async {
    final service = _ref.read(pushServiceProvider);
    final store = _ref.read(pushTokenStoreProvider);
    final user = _ref.read(authStateProvider).value ?? _ref.read(authRepositoryProvider).currentUser;
    if (!service.available || user == null) return null;
    try {
      if (!_ref.read(notificationsEnabledProvider)) {
        unawaited(_refresh?.cancel());
        _refresh = null;
        await store.save(null);
        await service.deleteToken();
        return null;
      }
      final permission = await service.requestPermission();
      if (permission == PushPermission.denied) return permission;
      final token = await service.token();
      if (token != null) await store.save(token);
      _refresh ??= service.tokenRefresh.listen((t) => store.save(t).catchError((Object _) {}));
      return permission;
    } catch (_) {
      // Réseau ou Firebase indisponible : on réessaiera au prochain démarrage.
      return null;
    }
  }

  /// Avant la déconnexion : ce téléphone ne reçoit plus les notifications du compte.
  Future<void> forget() async {
    unawaited(_refresh?.cancel());
    _refresh = null;
    try {
      await _ref.read(pushTokenStoreProvider).save(null);
    } catch (_) {}
  }

  void dispose() => _refresh?.cancel();
}

final pushRegistrationProvider = Provider<PushRegistration>((ref) {
  final r = PushRegistration(ref);
  ref.onDispose(r.dispose);
  return r;
});
