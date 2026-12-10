import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_launcher/share_launcher.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  group('ShareLauncher', () {
    test('shares text using the existing provider', () async {
      String? sharedText;

      final launcher = ShareLauncher(
        shareProvider: (text) async {
          sharedText = text;
        },
      );

      await launcher.share(text: 'Existing shared text');

      expect(sharedText, 'Existing shared text');
    });

    test('wraps text-sharing errors in ShareFailure', () async {
      final launcher = ShareLauncher(
        shareProvider: (_) async {
          throw StateError('Text sharing failed.');
        },
      );

      expect(
        () => launcher.share(text: 'Content'),
        throwsA(isA<ShareFailure>()),
      );
    });

    test('shares backup bytes as an XFile', () async {
      ShareParams? receivedParameters;

      final launcher = ShareLauncher(
        shareProvider: (_) async {},
        shareFileProvider: (parameters) async {
          receivedParameters = parameters;

          return const ShareResult('destination', ShareResultStatus.success);
        },
      );

      final result = await launcher.shareFile(
        bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
        fileName: 'zero_is_backup.backup',
        mimeType: 'application/octet-stream',
        title: 'Zero IS backup',
        subject: 'Data backup',
      );

      expect(result, ShareFileResult.completed);
      expect(receivedParameters, isNotNull);
      expect(receivedParameters!.files, hasLength(1));

      final sharedFile = receivedParameters!.files!.single;

      expect(receivedParameters!.fileNameOverrides, <String>[
        'zero_is_backup.backup',
      ]);

      expect(sharedFile.mimeType, 'application/octet-stream');

      expect(await sharedFile.readAsBytes(), orderedEquals(<int>[1, 2, 3, 4]));
    });

    test('maps dismissed sharing result', () async {
      final launcher = ShareLauncher(
        shareProvider: (_) async {},
        shareFileProvider: (_) async {
          return const ShareResult('', ShareResultStatus.dismissed);
        },
      );

      final result = await launcher.shareFile(
        bytes: Uint8List.fromList(<int>[1]),
        fileName: 'backup.backup',
        mimeType: 'application/octet-stream',
      );

      expect(result, ShareFileResult.dismissed);
    });

    test('maps unavailable sharing result', () async {
      final launcher = ShareLauncher(
        shareProvider: (_) async {},
        shareFileProvider: (_) async {
          return const ShareResult('', ShareResultStatus.unavailable);
        },
      );

      final result = await launcher.shareFile(
        bytes: Uint8List.fromList(<int>[1]),
        fileName: 'backup.backup',
        mimeType: 'application/octet-stream',
      );

      expect(result, ShareFileResult.unavailable);
    });

    test('rejects empty backup bytes', () async {
      const launcher = ShareLauncher();

      expect(
        () => launcher.shareFile(
          bytes: Uint8List(0),
          fileName: 'backup.backup',
          mimeType: 'application/octet-stream',
        ),
        throwsA(isA<ShareFailure>()),
      );
    });

    test('rejects an empty file name', () async {
      const launcher = ShareLauncher();

      expect(
        () => launcher.shareFile(
          bytes: Uint8List.fromList(<int>[1]),
          fileName: '',
          mimeType: 'application/octet-stream',
        ),
        throwsA(isA<ShareFailure>()),
      );
    });

    test('rejects an empty MIME type', () async {
      const launcher = ShareLauncher();

      expect(
        () => launcher.shareFile(
          bytes: Uint8List.fromList(<int>[1]),
          fileName: 'backup.backup',
          mimeType: '',
        ),
        throwsA(isA<ShareFailure>()),
      );
    });

    test('sanitizes unsafe file name characters', () async {
      ShareParams? receivedParameters;

      final launcher = ShareLauncher(
        shareProvider: (_) async {},
        shareFileProvider: (parameters) async {
          receivedParameters = parameters;

          return const ShareResult('destination', ShareResultStatus.success);
        },
      );

      await launcher.shareFile(
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
        fileName: '../Zero IS Backup:2026.backup',
        mimeType: 'application/octet-stream',
      );

      expect(receivedParameters!.fileNameOverrides, <String>[
        'Zero_IS_Backup_2026.backup',
      ]);
    });

    test('wraps file-sharing errors in ShareFailure', () async {
      final launcher = ShareLauncher(
        shareProvider: (_) async {},
        shareFileProvider: (_) async {
          throw StateError('File sharing failed.');
        },
      );

      expect(
        () => launcher.shareFile(
          bytes: Uint8List.fromList(<int>[1]),
          fileName: 'backup.backup',
          mimeType: 'application/octet-stream',
        ),
        throwsA(isA<ShareFailure>()),
      );
    });
  });
}
