import 'dart:typed_data';
import 'model.dart';

class MeetingAudio {
  bool get supported => false;
  Future<bool> permission() async => false;
  Future<void> start(String id) async => throw UnsupportedError('Audio');
  Future<void> pause() async {}
  Future<void> resume() async {}
  Future<bool> stop() async => false;
  Future<double> amplitude() async => -160;
  Future<void> dispose() async {}
  Future<void> delete(String id) async {}
  Future<bool> exists(String id) async => false;
  Future<Uint8List> bytes(String id) async => throw UnsupportedError('Audio');
  Future<void> write(String id, Uint8List bytes) async =>
      throw UnsupportedError('Audio');
  Future<void> play(String id) async => throw UnsupportedError('Audio');
  Future<void> stopPlayback() async {}
  Future<void> download() async => throw UnsupportedError('Audio');
  Future<List<Segment>> transcribe(
    String id,
    String lang,
    void Function(double) progress,
  ) async => throw UnsupportedError('Audio');
}
