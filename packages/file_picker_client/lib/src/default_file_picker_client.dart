import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:file_picker_client/file_picker_client.dart';

/// Default implementation of [FilePickerClient].
final class DefaultFilePickerClient
    implements FilePickerClient {
  const DefaultFilePickerClient();

  @override
  Future<PickedFile?> pickFile({
    List<String>? allowedExtensions,
    int? maximumBytes,
  }) async {
    try {
      if (maximumBytes != null && maximumBytes <= 0) {
        throw ArgumentError.value(
          maximumBytes,
          'maximumBytes',
          'maximumBytes must be greater than zero.',
        );
      }

      final normalizedExtensions = _normalizeExtensions(
        allowedExtensions,
      );

      final result =
          await file_picker.FilePicker.platform.pickFiles(
        type: normalizedExtensions == null
            ? file_picker.FileType.any
            : file_picker.FileType.custom,
        allowedExtensions: normalizedExtensions,
        allowMultiple: false,
        withData: true,
      );

      if (result == null) {
        return null;
      }

      if (result.files.isEmpty) {
        throw  InvalidPickedFileFailure(
          StateError(
            'The file picker completed without returning a file.',
          ),
        );
      }

      final selectedFile = result.files.single;
      final selectedBytes = selectedFile.bytes;

      if (selectedBytes == null) {
        throw  ReadPickedFileFailure(
          StateError(
            'The selected file could not be loaded into memory.',
          ),
        );
      }
  
      if (selectedBytes.isEmpty) {
        throw const EmptyPickedFileFailure();
      }

      if (maximumBytes != null &&
          selectedBytes.lengthInBytes > maximumBytes) {
        throw PickedFileTooLargeFailure(
          actualBytes: selectedBytes.lengthInBytes,
          maximumBytes: maximumBytes,
        );
      }

      final extension = _resolveExtension(
        fileName: selectedFile.name,
        reportedExtension: selectedFile.extension,
      );

      if (normalizedExtensions != null &&
          !normalizedExtensions.contains(extension)) {
        throw UnsupportedPickedFileExtensionFailure(
          extension: extension,
          allowedExtensions: normalizedExtensions,
        );
      }

      return PickedFile(
        bytes: Uint8List.fromList(selectedBytes),
        name: selectedFile.name,
        extension: extension,
      );
    } on FilePickerFailure {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        PickFileFailure(error),
        stackTrace,
      );
    }
  }

  List<String>? _normalizeExtensions(
    List<String>? extensions,
  ) {
    if (extensions == null || extensions.isEmpty) {
      return null;
    }

    final normalized = extensions
        .map(_normalizeExtension)
        .where((extension) => extension.isNotEmpty)
        .toSet()
        .toList(growable: false);

    if (normalized.isEmpty) {
      throw ArgumentError.value(
        extensions,
        'allowedExtensions',
        'At least one valid extension is required.',
      );
    }

    return normalized;
  }

  String _resolveExtension({
    required String fileName,
    required String? reportedExtension,
  }) {
    final reported = _normalizeExtension(
      reportedExtension ?? '',
    );

    if (reported.isNotEmpty) {
      return reported;
    }

    final separatorIndex = fileName.lastIndexOf('.');

    if (separatorIndex < 0 ||
        separatorIndex == fileName.length - 1) {
      return '';
    }

    return _normalizeExtension(
      fileName.substring(separatorIndex + 1),
    );
  }

  String _normalizeExtension(String extension) {
    final normalized = extension.trim().toLowerCase();

    return normalized.startsWith('.')
        ? normalized.substring(1)
        : normalized;
  }
}