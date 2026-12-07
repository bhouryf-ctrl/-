import 'package:supabase_flutter/supabase_flutter.dart';

class Invitation {
  const Invitation({required this.code, required this.expiresAt});
  final String code;
  final DateTime expiresAt;

  /// Lien ouvert par l'application (et encodé dans le QR code).
  Uri get link => Uri(scheme: 'tn.alqadhiya.app', host: 'join', queryParameters: {'code': code});
}

enum HouseholdFailureKind {
  alreadyInHousehold,
  invitationNotFound,
  invitationUsed,
  invitationExpired,
  unknown,
}

class HouseholdFailure implements Exception {
  const HouseholdFailure(this.kind);
  final HouseholdFailureKind kind;

  static HouseholdFailure fromMessage(String message) => HouseholdFailure(switch (message) {
        'already_in_household' => HouseholdFailureKind.alreadyInHousehold,
        'invitation_not_found' => HouseholdFailureKind.invitationNotFound,
        'invitation_used' => HouseholdFailureKind.invitationUsed,
        'invitation_expired' => HouseholdFailureKind.invitationExpired,
        _ => HouseholdFailureKind.unknown,
      });
}

/// Extrait un code d'invitation d'un lien, d'un QR code ou d'une saisie.
String? parseInvitationCode(String raw) {
  final text = raw.trim();
  final uri = Uri.tryParse(text);
  final fromLink = (uri != null && uri.host == 'join') ? uri.queryParameters['code'] : null;
  final code = (fromLink ?? text).toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^[A-Z0-9]{8}$').hasMatch(code) ? code : null;
}

abstract interface class HouseholdRepository {
  /// Foyer de l'utilisateur connecté, ou null s'il n'en a pas encore.
  Future<String?> myHouseholdId();
  Future<String> createHousehold(String name);
  Future<Invitation> createInvitation();
  Future<String> acceptInvitation(String code);
}

class SupabaseHouseholdRepository implements HouseholdRepository {
  SupabaseHouseholdRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<String?> myHouseholdId() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return null;
    final row = await _db.from('profiles').select('household_id').eq('id', uid).maybeSingle();
    return row?['household_id'] as String?;
  }

  @override
  Future<String> createHousehold(String name) =>
      _rpc<String>('create_household', {'p_name': name});

  @override
  Future<Invitation> createInvitation() async {
    final rows = await _rpc<List<dynamic>>('create_invitation', null);
    final r = rows.first as Map<String, dynamic>;
    return Invitation(code: r['code'] as String, expiresAt: DateTime.parse(r['expires_at'] as String));
  }

  @override
  Future<String> acceptInvitation(String code) =>
      _rpc<String>('accept_invitation', {'p_code': code});

  Future<T> _rpc<T>(String fn, Map<String, dynamic>? params) async {
    try {
      return await _db.rpc(fn, params: params) as T;
    } on PostgrestException catch (e) {
      throw HouseholdFailure.fromMessage(e.message);
    }
  }
}
