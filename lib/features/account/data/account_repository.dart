import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Member {
  const Member({required this.id, this.name});
  final String id;
  final String? name;
}

/// Compte et foyer dans les réglages ; export et suppression passent par
/// l'Edge Function `account` (la clé de service ne quitte pas le serveur).
abstract interface class AccountRepository {
  Future<String?> displayName();
  Future<void> setDisplayName(String name);
  Future<List<Member>> members(String householdId);
  Future<String?> householdName(String householdId);
  Future<void> renameHousehold(String householdId, String name);

  /// Toutes les données du compte et du foyer, en JSON lisible.
  Future<String> exportJson();
  Future<void> deleteAccount();
}

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._db);
  final SupabaseClient _db;

  String get _uid => _db.auth.currentUser!.id;

  @override
  Future<String?> displayName() async {
    final row = await _db.from('profiles').select('display_name').eq('id', _uid).maybeSingle();
    return row?['display_name'] as String?;
  }

  @override
  Future<void> setDisplayName(String name) async =>
      await _db.from('profiles').update({'display_name': name.trim()}).eq('id', _uid);

  @override
  Future<List<Member>> members(String householdId) async {
    final rows = await _db
        .from('profiles')
        .select('id, display_name')
        .eq('household_id', householdId)
        .order('created_at');
    return [for (final r in rows) Member(id: r['id'] as String, name: r['display_name'] as String?)];
  }

  @override
  Future<String?> householdName(String householdId) async {
    final row = await _db.from('households').select('name').eq('id', householdId).maybeSingle();
    return row?['name'] as String?;
  }

  @override
  Future<void> renameHousehold(String householdId, String name) async =>
      await _db.from('households').update({'name': name.trim()}).eq('id', householdId);

  @override
  Future<String> exportJson() async {
    final res = await _db.functions.invoke('account', body: {'action': 'export'});
    return const JsonEncoder.withIndent('  ').convert(res.data);
  }

  @override
  Future<void> deleteAccount() async {
    await _db.functions.invoke('account', body: {'action': 'delete'});
  }
}

/// Partage du fichier exporté (feuille de partage du téléphone).
abstract interface class ExportSharer {
  Future<void> share(String json, {required String subject});
}

class FileExportSharer implements ExportSharer {
  const FileExportSharer();

  @override
  Future<void> share(String json, {required String subject}) async {
    final day = DateTime.now().toIso8601String().substring(0, 10);
    if (kIsWeb) {
      // Navigateur : le fichier est téléchargé directement.
      await SharePlus.instance.share(
        ShareParams(
          subject: subject,
          files: [XFile.fromData(utf8.encode(json), mimeType: 'application/json', name: 'alqadhiya-$day.json')],
          fileNameOverrides: ['alqadhiya-$day.json'],
        ),
      );
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/alqadhiya-$day.json');
    await file.writeAsString(json);
    await SharePlus.instance.share(
      ShareParams(
        subject: subject,
        files: [XFile(file.path, mimeType: 'application/json')],
      ),
    );
  }
}
