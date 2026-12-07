import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../data/voice_recorder.dart';
import '../data/voice_repository.dart';

final voiceRepositoryProvider = Provider<VoiceRepository>(
  (ref) => Env.isSupabaseConfigured
      ? SupabaseVoiceRepository(Supabase.instance.client)
      : const UnavailableVoiceRepository(),
);

final voiceRecorderProvider = Provider<VoiceRecorder>((ref) => RecordVoiceRecorder());

/// Moteur de transcription choisi dans les réglages, gardé sur le téléphone.
class VoiceEngineSetting extends Notifier<VoiceEngine> {
  static const _key = 'voice_engine';

  @override
  VoiceEngine build() {
    _load();
    return VoiceEngine.google;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(_key);
      final engine = VoiceEngine.values.where((e) => e.name == saved).firstOrNull;
      if (engine != null) state = engine;
    } catch (_) {
      // Stockage indisponible : on garde le moteur par défaut.
    }
  }

  Future<void> set(VoiceEngine engine) async {
    state = engine;
    try {
      await (await SharedPreferences.getInstance()).setString(_key, engine.name);
    } catch (_) {}
  }
}

final voiceEngineProvider = NotifierProvider<VoiceEngineSetting, VoiceEngine>(VoiceEngineSetting.new);
