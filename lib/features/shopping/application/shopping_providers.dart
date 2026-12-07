import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../lists/domain/models.dart';
import '../../products/data/product_lookup_repository.dart';
import '../domain/verdict.dart';

/// Son et vibration d'un verdict (F06).
abstract interface class VerdictFeedback {
  Future<void> play(Verdict verdict);
}

class DeviceVerdictFeedback implements VerdictFeedback {
  DeviceVerdictFeedback({required this.enabled});

  /// Réglage « الصوت والرعشة » : coupé, le verdict reste visuel.
  final bool Function() enabled;
  final _player = AudioPlayer();
  bool _configured = false;

  /// Un petit son discret : il se mélange à la musique au lieu de la couper,
  /// et se tait quand le téléphone est en silencieux (iOS).
  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    await _player.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.ambient,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
  }

  @override
  Future<void> play(Verdict verdict) async {
    if (!enabled()) return;
    switch (verdict) {
      case Verdict.match:
        await HapticFeedback.mediumImpact();
      case Verdict.close:
        await HapticFeedback.heavyImpact();
      case Verdict.different:
        await HapticFeedback.vibrate();
    }
    try {
      await _configure();
      await _player.stop();
      await _player.play(AssetSource('sounds/${verdict.name}.wav'));
    } catch (_) {
      // Son indisponible (mode silencieux, émulateur) : la couleur et la vibration suffisent.
    }
  }
}

/// Réglage « الصوت والرعشة » pendant les courses, gardé sur le téléphone.
class SoundsEnabled extends Notifier<bool> {
  static const _key = 'sounds_on';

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

final soundsEnabledProvider = NotifierProvider<SoundsEnabled, bool>(SoundsEnabled.new);

/// Garde l'écran allumé pendant les courses (F11).
abstract interface class ScreenAwake {
  Future<void> keepOn(bool on);
}

class WakelockScreenAwake implements ScreenAwake {
  @override
  Future<void> keepOn(bool on) => on ? WakelockPlus.enable() : WakelockPlus.disable();
}

final verdictFeedbackProvider = Provider<VerdictFeedback>(
  (ref) => DeviceVerdictFeedback(enabled: () => ref.read(soundsEnabledProvider)),
);
final screenAwakeProvider = Provider<ScreenAwake>((ref) => WakelockScreenAwake());

/// Délai maximal pour lire un code-barres inconnu de la liste.
const scanLookupTimeout = Duration(seconds: 3);

/// Produit correspondant au code scanné : d'abord parmi les articles déjà chargés
/// (réponse immédiate), sinon via lookup-product, sans bloquer plus de 3 secondes.
///
/// Sans réseau, seuls les produits déjà connus du foyer servent ([known]).
Future<ProductDetails?> resolveScannedProduct(
  String barcode,
  List<ListItem> items,
  ProductLookupRepository lookup, {
  Future<ProductDetails?> Function(String barcode)? known,
  bool online = true,
}) async {
  for (final i in items) {
    if (i.product.barcode == barcode) return i.product;
  }
  final local = await known?.call(barcode).catchError((Object _) => null);
  if (local != null || !online) return local;
  try {
    return await lookup.byBarcode(barcode).timeout(scanLookupTimeout);
  } catch (_) {
    return null;
  }
}
