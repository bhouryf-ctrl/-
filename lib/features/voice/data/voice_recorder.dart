import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Enregistrement du micro en PCM 16 bits mono 16 kHz, rendu sous forme de fichier WAV.
abstract interface class VoiceRecorder {
  Future<bool> hasPermission();
  Future<void> start();

  /// Arrête et renvoie le WAV enregistré.
  Future<Uint8List> stop();
  Future<void> cancel();
}

const voiceSampleRate = 16000;

/// Ajoute l'en-tête WAV (44 octets) à des échantillons PCM 16 bits mono.
Uint8List wavFromPcm16(Uint8List pcm, {int sampleRate = voiceSampleRate}) {
  final header = ByteData(44);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      header.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + pcm.length, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little); // PCM
  header.setUint16(22, 1, Endian.little); // mono
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * 2, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  header.setUint32(40, pcm.length, Endian.little);
  return Uint8List.fromList([...header.buffer.asUint8List(), ...pcm]);
}

class RecordVoiceRecorder implements VoiceRecorder {
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _sub;
  final _pcm = BytesBuilder(copy: false);

  @override
  Future<bool> hasPermission() => (_recorder ??= AudioRecorder()).hasPermission();

  @override
  Future<void> start() async {
    final recorder = _recorder ??= AudioRecorder();
    _pcm.clear();
    final stream = await recorder.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: voiceSampleRate,
      numChannels: 1,
    ));
    _sub = stream.listen(_pcm.add);
  }

  @override
  Future<Uint8List> stop() async {
    await _recorder?.stop();
    await _sub?.cancel();
    _sub = null;
    return wavFromPcm16(_pcm.takeBytes());
  }

  @override
  Future<void> cancel() async {
    await _recorder?.cancel();
    await _sub?.cancel();
    _sub = null;
    _pcm.clear();
  }
}
