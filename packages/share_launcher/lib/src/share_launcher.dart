import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:share_plus/share_plus.dart';

/// {@template share_failure}
/// A failure produced by the share launcher.
/// {@endtemplate}
class ShareFailure with EquatableMixin implements Exception {
  /// {@macro share_failure}
  const ShareFailure(this.error);

  /// The error that caused sharing to fail.
  final Object error;

  @override
  List<Object?> get props => <Object?>[error];

  @override
  String toString() => 'ShareFailure(error: $error)';
}

/// Provides the existing text-sharing functionality.
///
/// This typedef is retained so existing users and tests of [ShareLauncher]
/// do not break.
typedef ShareProvider = Future<void> Function(String text);

/// Provides file-sharing functionality.
///
/// The provider is injectable so file sharing can be tested without opening
/// the platform share sheet.
typedef ShareFileProvider =
    Future<ShareResult> Function(ShareParams parameters);

/// Describes the outcome of a native file-sharing operation.
enum ShareFileResult {
  /// The platform reported that the file was shared successfully.
  completed,

  /// The user dismissed the native share sheet.
  dismissed,

  /// The platform could not determine the sharing outcome.
  unavailable,
}

/// {@template share_launcher}
/// Opens the operating system's native share sheet.
///
/// Existing text sharing remains available through [share]. Physical files
/// can be shared through [shareFile].
/// {@endtemplate}
class ShareLauncher {
  /// {@macro share_launcher}
  const ShareLauncher({
    ShareProvider? shareProvider,
    ShareFileProvider? shareFileProvider,
  }) : _shareProvider = shareProvider ?? Share.share,
       _shareFileProvider = shareFileProvider;

  final ShareProvider _shareProvider;
  final ShareFileProvider? _shareFileProvider;

  /// Opens the native share sheet for text.
  ///
  /// This method is retained unchanged for all existing application features.
  Future<void> share({required String text}) async {
    try {
      await _shareProvider(text);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ShareFailure(error), stackTrace);
    }
  }

  /// Opens the native share sheet with a physical file created from [bytes].
  ///
  /// The receiving application sees the shared content as a file named
  /// [fileName]. No permanent file is created by the application.
  Future<ShareFileResult> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? text,
    String? subject,
    String? title,
  }) async {
    try {
      _validateFile(bytes: bytes, fileName: fileName, mimeType: mimeType);

      final sanitizedFileName = _sanitizeFileName(fileName);

      final file = XFile.fromData(bytes, mimeType: mimeType.trim());

      final parameters = ShareParams(
        files: <XFile>[file],
        fileNameOverrides: <String>[sanitizedFileName],
        text: _normalizeOptionalText(text),
        subject: _normalizeOptionalText(subject),
        title: _normalizeOptionalText(title),
      );
      final provider = _shareFileProvider ?? SharePlus.instance.share;

      final result = await provider(parameters);

      return switch (result.status) {
        ShareResultStatus.success => ShareFileResult.completed,
        ShareResultStatus.dismissed => ShareFileResult.dismissed,
        ShareResultStatus.unavailable => ShareFileResult.unavailable,
      };
    } on ShareFailure {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ShareFailure(error), stackTrace);
    }
  }

  void _validateFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    if (bytes.isEmpty) {
      throw const ShareFailure(
        FormatException('The shared file cannot be empty.'),
      );
    }

    if (fileName.trim().isEmpty) {
      throw const ShareFailure(
        FormatException('The shared file name cannot be empty.'),
      );
    }

    if (mimeType.trim().isEmpty) {
      throw const ShareFailure(
        FormatException('The shared file MIME type cannot be empty.'),
      );
    }
  }

  String _sanitizeFileName(String fileName) {
    final trimmedFileName = fileName.trim();

    // Remove path information so callers cannot write or expose arbitrary
    // paths through the shared file name.
    final pathSegments = trimmedFileName.split(RegExp(r'[/\\]'));

    final baseName = pathSegments.last;

    final sanitized = baseName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

    if (sanitized.isEmpty || sanitized == '.' || sanitized == '..') {
      throw const ShareFailure(
        FormatException('The shared file name is invalid.'),
      );
    }

    return sanitized;
  }

  String? _normalizeOptionalText(String? value) {
    final normalized = value?.trim();

    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return normalized;
  }
}
