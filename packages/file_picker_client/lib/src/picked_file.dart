import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A file selected using the native file picker.
final class PickedFile extends Equatable {
  const PickedFile({
    required this.bytes,
    required this.name,
    required this.extension,
  });

  /// Raw file contents.
  final Uint8List bytes;

  /// Original file name.
  final String name;

  /// Lowercase extension without a leading period.
  final String extension;

  /// Actual size calculated from the loaded bytes.
  int get size => bytes.lengthInBytes;

  @override
  List<Object> get props => <Object>[
    bytes,
    name,
    extension,
  ];
}