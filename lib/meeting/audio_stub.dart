import 'dart:math' as math;
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'mobile_preview.dart';
import 'model.dart';

/// The non-native implementation simulates the recorder only in debug preview.
/// No microphone, real Whisper model, native player, or audio upload is used.
class MeetingAudio {
  final _random = math.Random();
  String? _active;
  bool _paused = false;
  int _playGeneration = 0;
  bool get supported => meetingMobilePreview;
  void _require() {
    if (!supported) throw UnsupportedError('Audio');
  }

  String _key(String id) => 'meeting_preview_audio_$id';
  Future<bool> permission() async => supported;
  Future<void> start(String id) async {
    _require();
    _active = id;
    _paused = false;
  }

  Future<void> pause() async {
    _paused = true;
  }

  Future<void> resume() async {
    _paused = false;
  }

  Future<bool> stop() async {
    final id = _active;
    _active = null;
    _paused = false;
    if (!supported || id == null) return false;
    return (await SharedPreferences.getInstance()).setBool(_key(id), true);
  }

  Future<double> amplitude() async =>
      _active == null || _paused ? -160.0 : -48.0 + _random.nextDouble() * 42;
  Future<void> dispose() async {
    _active = null;
    await stopPlayback();
  }

  Future<void> delete(String id) async {
    if (supported)
      await (await SharedPreferences.getInstance()).remove(_key(id));
  }

  Future<bool> exists(String id) async =>
      supported &&
      ((await SharedPreferences.getInstance()).getBool(_key(id)) ?? false);
  Future<Uint8List> bytes(String id) async {
    _require();
    if (!await exists(id)) throw StateError('Missing sample');
    // A valid one-second, 16 kHz, mono PCM WAV containing silence.
    const length = 32000;
    final data = ByteData(44 + length);
    void tag(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        data.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    tag(0, 'RIFF');
    data.setUint32(4, 36 + length, Endian.little);
    tag(8, 'WAVE');
    tag(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, 16000, Endian.little);
    data.setUint32(28, 32000, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    tag(36, 'data');
    data.setUint32(40, length, Endian.little);
    return data.buffer.asUint8List();
  }

  Future<void> write(String id, Uint8List bytes) async {
    _require();
    throw UnsupportedError('Preview audio import');
  }

  Future<void> play(String id) async {
    _require();
    if (!await exists(id)) throw StateError('Missing sample');
    final generation = ++_playGeneration;
    for (var i = 0; i < 15 && generation == _playGeneration; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> stopPlayback() async {
    _playGeneration++;
  }

  Future<void> download() async {
    _require();
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  Future<List<Segment>> transcribe(
    String id,
    String lang,
    void Function(double) progress,
  ) async {
    _require();
    if (!await exists(id)) throw StateError('Missing sample');
    for (var i = 0; i <= 100; i += 10) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      progress(i.toDouble());
    }
    return [Segment(seconds: 0, text: previewTranscript(lang))];
  }
}
