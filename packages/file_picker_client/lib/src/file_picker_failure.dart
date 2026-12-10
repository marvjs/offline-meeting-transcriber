import 'package:equatable/equatable.dart';

/// Base failure for native file picker operations.
sealed class FilePickerFailure
    with EquatableMixin
    implements Exception {
  const FilePickerFailure(this.error);

  final Object error;

  @override
  List<Object> get props => <Object>[error];

  @override
  String toString() => '$runtimeType(error: $error)';
}

/// The native file picker could not be opened or completed.
final class PickFileFailure extends FilePickerFailure {
  const PickFileFailure(super.error);
}

/// The selected file could not be read.
final class ReadPickedFileFailure extends FilePickerFailure {
  const ReadPickedFileFailure(super.error);
}

/// The picker returned an invalid result.
final class InvalidPickedFileFailure
    extends FilePickerFailure {
  const InvalidPickedFileFailure(super.error);
}

/// The selected file contains no data.
final class EmptyPickedFileFailure
    extends FilePickerFailure {
  const EmptyPickedFileFailure()
      : super('The selected file is empty.');
}

/// The selected file is larger than the permitted limit.
final class PickedFileTooLargeFailure
    extends FilePickerFailure {
  const PickedFileTooLargeFailure({
    required this.actualBytes,
    required this.maximumBytes,
  }) : super(
         'The selected file contains $actualBytes bytes. '
         'The maximum allowed size is $maximumBytes bytes.',
       );

  final int actualBytes;
  final int maximumBytes;

  @override
  List<Object> get props => <Object>[
    actualBytes,
    maximumBytes,
  ];
}

/// The selected file does not have an accepted extension.
final class UnsupportedPickedFileExtensionFailure
    extends FilePickerFailure {
  const UnsupportedPickedFileExtensionFailure({
    required this.extension,
    required this.allowedExtensions,
  }) : super(
         'The selected file extension "$extension" is not supported.',
       );

  final String extension;
  final List<String> allowedExtensions;

  @override
  List<Object> get props => <Object>[
    extension,
    allowedExtensions,
  ];
}