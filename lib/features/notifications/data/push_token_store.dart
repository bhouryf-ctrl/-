import 'package:supabase_flutter/supabase_flutter.dart';

/// Jeton de l'appareil dans `profiles.push_token` (null : plus de notifications).
abstract interface class PushTokenStore {
  Future<void> save(String? token);
}

class SupabasePushTokenStore implements PushTokenStore {
  SupabasePushTokenStore(this._db);
  final SupabaseClient _db;

  @override
  Future<void> save(String? token) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return;
    await _db.from('profiles').update({'push_token': token}).eq('id', uid);
  }
}

class NoPushTokenStore implements PushTokenStore {
  const NoPushTokenStore();
  @override
  Future<void> save(String? token) async {}
}
