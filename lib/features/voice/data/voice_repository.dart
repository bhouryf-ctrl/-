import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../lists/domain/models.dart';

/// Moteurs de transcription comparés sur le tunisien (réglage de l'application).
enum VoiceEngine { google, openai }

/// Article compris dans la dictée, à confirmer avant l'ajout.
class VoiceItem {
  const VoiceItem({
    required this.label,
    required this.quantity,
    required this.unit,
    required this.unitGuessed,
    required this.categorySlug,
  });

  final String label;
  final num quantity;
  final ItemUnit unit;
  final bool unitGuessed;
  final String categorySlug;

  factory VoiceItem.fromJson(Map<String, dynamic> j) => VoiceItem(
        label: j['label'] as String? ?? '',
        quantity: (j['quantity'] as num?) ?? 1,
        unit: ItemUnit.values.where((u) => u.name == j['unit']).firstOrNull ?? ItemUnit.piece,
        unitGuessed: j['unit_guessed'] == true || !ItemUnit.values.any((u) => u.name == j['unit']),
        categorySlug: j['category'] as String? ?? Category.fallbackSlug,
      );
}

class VoiceResult {
  const VoiceResult({required this.transcript, required this.items, this.engine});
  final String transcript;
  final List<VoiceItem> items;
  final VoiceEngine? engine;
}

enum VoiceFailureKind { nothingHeard, unavailable, unknown }

class VoiceFailure implements Exception {
  const VoiceFailure(this.kind);
  final VoiceFailureKind kind;

  @override
  String toString() => 'VoiceFailure($kind)';
}

/// Appels à l'Edge Function `parse-voice` (aucune clé externe dans l'application).
abstract interface class VoiceRepository {
  /// [lang] : langue de l'application (ar, fr ou en) ; les articles reviennent écrits dans cette langue.
  Future<VoiceResult> parse(Uint8List wav, {required VoiceEngine engine, String lang = 'ar'});
}

class SupabaseVoiceRepository implements VoiceRepository {
  SupabaseVoiceRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<VoiceResult> parse(Uint8List wav, {required VoiceEngine engine, String lang = 'ar'}) async {
    try {
      final res = await _db.functions.invoke(
        'parse-voice',
        body: {'audio': base64Encode(wav), 'engine': engine.name, 'lang': lang},
      );
      final data = (res.data as Map).cast<String, dynamic>();
      return VoiceResult(
        transcript: data['transcript'] as String? ?? '',
        engine: VoiceEngine.values.where((e) => e.name == data['engine']).firstOrNull,
        items: [
          for (final i in (data['items'] as List? ?? const []).whereType<Map>())
            VoiceItem.fromJson(i.cast<String, dynamic>()),
        ],
      );
    } on FunctionException catch (e) {
      final code = e.details is Map ? (e.details as Map)['error'] : null;
      throw VoiceFailure(switch (code) {
        'nothing_heard' => VoiceFailureKind.nothingHeard,
        'voice_unavailable' => VoiceFailureKind.unavailable,
        _ when e.status == 404 => VoiceFailureKind.unavailable,
        _ => VoiceFailureKind.unknown,
      });
    }
  }
}

class UnavailableVoiceRepository implements VoiceRepository {
  const UnavailableVoiceRepository();

  @override
  Future<VoiceResult> parse(Uint8List wav, {required VoiceEngine engine, String lang = 'ar'}) =>
      Future.error(const VoiceFailure(VoiceFailureKind.unavailable));
}
