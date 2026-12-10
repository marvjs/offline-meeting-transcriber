import 'package:file_picker_client/src/picked_file.dart';

/// {@template file_picker_client}
/// Selects files using the operating system's native file picker.
/// {@endtemplate}
abstract interface class FilePickerClient {
  /// Opens the native file picker and returns the selected file.
  ///
  /// Returns `null` only when the user cancels the operation.
  Future<PickedFile?> pickFile({
    List<String>? allowedExtensions,
    int? maximumBytes,
  });
}