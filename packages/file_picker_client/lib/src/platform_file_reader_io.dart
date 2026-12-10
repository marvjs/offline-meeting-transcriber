import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> readFileBytesFromPath(String path) async {
  final file = File(path);

  if (!await file.exists()) {
    throw FileSystemException(
      'The selected file does not exist.',
      path,
    );
  }

  return file.readAsBytes();
}