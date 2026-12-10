import 'dart:typed_data';

Future<Uint8List> readFileBytesFromPath(String path) {
  throw UnsupportedError(
    'Reading a selected file from a filesystem path is not supported '
    'on the web.',
  );
}