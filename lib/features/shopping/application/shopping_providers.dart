import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../lists/domain/models.dart';
import '../../products/data/product_lookup_repository.dart';
import '../domain/verdict.dart';

/// Son et vibration d'un verdict (F06).
abstract interface class VerdictFeedback {
  Future<void> play(Verdict verdict);
}

class DeviceVerdictFeedback implements VerdictFeedback {
  final _player = AudioPlayer();

  @override
  Future<void> play(Verdict verdict) async {
    switch (verdict) {
      case Verdict.match:
        await HapticFeedback.mediumImpact();
      case Verdict.close:
        await HapticFeedback.heavyImpact();
      case Verdict.different:
        await HapticFeedback.vibrate();
    }
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/${verdict.name}.wav'));
    } catch (_) {
      // Son indisponible (mode silencieux, émulateur) : la couleur et la vibration suffisent.
    }
  }
}

/// Garde l'écran allumé pendant les courses (F11).
abstract interface class ScreenAwake {
  Future<void> keepOn(bool on);
}

class WakelockScreenAwake implements ScreenAwake {
  @override
  Future<void> keepOn(bool on) => on ? WakelockPlus.enable() : WakelockPlus.disable();
}

final verdictFeedbackProvider = Provider<VerdictFeedback>((ref) => DeviceVerdictFeedback());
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
