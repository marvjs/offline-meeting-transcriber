import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:whisper_ggml/whisper_ggml.dart';
import 'model.dart';

class MeetingAudio {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final _whisper = WhisperController();
  bool get supported => Platform.isAndroid || Platform.isIOS;
  Future<String> _path(String id) async {
    if (!RegExp(r'^[a-zA-Z0-9_-]{1,80}$').hasMatch(id))
      throw FormatException('Invalid ID');
    final dir = Directory(
      '${(await getApplicationSupportDirectory()).path}/meeting_audio',
    );
    await dir.create(recursive: true);
    return '${dir.path}/$id.wav';
  }

  Future<bool> permission() => _recorder.hasPermission();
  Future<void> start(String id) async {
    await _player.stop();
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: await _path(id),
    );
  }

  Future<void> pause() => _recorder.pause();
  Future<void> resume() => _recorder.resume();
  Future<bool> stop() async {
    final p = await _recorder.stop();
    return p != null && await File(p).exists() && await File(p).length() > 44;
  }

  Future<double> amplitude() async => (await _recorder.getAmplitude()).current;
  Future<void> dispose() async {
    await _recorder.dispose();
    await _player.dispose();
  }

  Future<void> delete(String id) async {
    final f = File(await _path(id));
    if (await f.exists()) await f.delete();
  }

  Future<bool> exists(String id) async {
    final f = File(await _path(id));
    return await f.exists() && await f.length() > 44;
  }

  Future<Uint8List> bytes(String id) async =>
      File(await _path(id)).readAsBytes();
  Future<void> write(String id, Uint8List bytes) async {
    await File(await _path(id)).writeAsBytes(bytes, flush: true);
  }

  Future<void> play(String id) async {
    await _player.setFilePath(await _path(id));
    await _player.play();
  }

  Future<void> stopPlayback() => _player.stop();
  Future<void> download() async {
    await _whisper.downloadModel(WhisperModel.tiny);
  }

  Future<List<Segment>> transcribe(
    String id,
    String lang,
    void Function(double) progress,
  ) async {
    final result = await _whisper.transcribe(
      model: WhisperModel.tiny,
      audioPath: await _path(id),
      lang: lang,
      withSegments: true,
      onProgress: (n) => progress(n.toDouble()),
    );
    if (result == null) throw StateError('No transcript');
    final t = result.transcription;
    final segments = t.segments;
    if (segments != null && segments.isNotEmpty)
      return segments
          .map((s) => Segment(seconds: s.fromTs.inSeconds, text: s.text.trim()))
          .where((s) => s.text.isNotEmpty)
          .toList();
    return t.text.trim().isEmpty ? [] : [Segment(text: t.text.trim())];
  }
}
