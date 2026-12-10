import 'package:data_backup_repository/data_backup_repository.dart';
import 'package:encryption_client/encryption_client.dart';
import 'package:file_picker_client/file_picker_client.dart';
import 'package:local_database_client/local_database_client.dart';
import 'package:share_launcher/share_launcher.dart';

/// Manages encrypted application data exports and restorations.
final class DataBackupRepository {
  DataBackupRepository({
    required LocalDatabaseClient localDatabaseClient,
    required ShareLauncher shareLauncher,
    required FilePickerClient filePickerClient,
    required DataBackupStorage storage,
    required EncryptionClient encryptionClient,
    required Set<String> collectionsToBackup,
  }) : _localDatabaseClient = localDatabaseClient,
       _shareLauncher = shareLauncher,
       _filePickerClient = filePickerClient,
       _storage = storage,
       _encryptionClient = encryptionClient,
       _collectionsToBackup = _normalizeCollections(
         collectionsToBackup,
       );

  static const String backupFileExtension = 'backup';

  static const String backupMimeType =
      'application/octet-stream';

  static const int maximumBackupFileBytes =
      50 * 1024 * 1024;

  final LocalDatabaseClient _localDatabaseClient;
  final ShareLauncher _shareLauncher;
  final FilePickerClient _filePickerClient;
  final DataBackupStorage _storage;
  final EncryptionClient _encryptionClient;
  final Set<String> _collectionsToBackup;

  /// Creates, encrypts, and shares a backup file.
  Future<DataBackupExportResult> exportData({
    required String passphrase,
  }) async {
    try {
      _validatePassphrase(passphrase);

      final createdAt = DateTime.now().toUtc();

      final collections =
          <String, List<Map<String, dynamic>>>{};

      final sortedCollectionNames =
          _collectionsToBackup.toList(growable: false)
            ..sort();

      for (final collection in sortedCollectionNames) {
        final records = await _localDatabaseClient.readAll(
          collection: collection,
        );

        collections[collection] =
            List<Map<String, dynamic>>.unmodifiable(
          records.map(
            (record) => Map<String, dynamic>.from(record),
          ),
        );
      }

      final envelope = DataBackupEnvelope.create(
        createdAt: createdAt,
        collections: collections,
      );

      final encryptedData = await _encryptionClient.encrypt(
        clearText: envelope.toUtf8Bytes(),
        passphrase: passphrase,
      );

      final fileName = _createBackupFileName(createdAt);

      final shareResult = await _shareLauncher.shareFile(
        bytes: encryptedData.toBytes(),
        fileName: fileName,
        mimeType: backupMimeType,
        title: 'Application data backup',
        subject: 'Application data backup',
      );

      final status = switch (shareResult) {
        ShareFileResult.completed =>
          DataBackupExportStatus.completed,
        ShareFileResult.dismissed =>
          DataBackupExportStatus.dismissed,
        ShareFileResult.unavailable =>
          DataBackupExportStatus.unavailable,
      };

      if (status == DataBackupExportStatus.completed) {
        await _storage.setLastBackupAt(
          value: createdAt,
        );
      }

      return DataBackupExportResult(
        status: status,
        fileName: fileName,
        createdAt: createdAt,
        collectionCount: collections.length,
        recordCount: envelope.recordCount,
      );
    } on DataBackupFailure {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ExportDataFailure(error),
        stackTrace,
      );
    }
  }

  /// Selects, decrypts, validates, and restores a backup file.
  ///
  /// Returns a cancelled result when the user dismisses the native file
  /// picker. Cancellation is not considered a failure.
  Future<DataBackupImportResult> importData({
    required String passphrase,
  }) async {
    try {
      _validatePassphrase(passphrase);

      final pickedFile = await _filePickerClient.pickFile(
        allowedExtensions: const <String>[
          backupFileExtension,
        ],
        maximumBytes: maximumBackupFileBytes,
      );

      if (pickedFile == null) {
        return const DataBackupImportResult.cancelled();
      }

      if (pickedFile.extension.toLowerCase() !=
          backupFileExtension) {
        throw InvalidBackupFileFailure(
          FormatException(
            'Expected a .$backupFileExtension file but received '
            '"${pickedFile.name}".',
          ),
        );
      }

      final EncryptedData encryptedData;

      try {
        encryptedData = EncryptedData.fromBytes(
          pickedFile.bytes,
        );
      } catch (error) {
        throw InvalidBackupFileFailure(error);
      }

      final clearText = await _encryptionClient.decrypt(
        encryptedData: encryptedData,
        passphrase: passphrase,
      );

      final DataBackupEnvelope envelope;

      try {
        envelope = DataBackupEnvelope.fromUtf8Bytes(
          clearText,
        );
      } catch (error) {
        throw InvalidBackupFileFailure(error);
      }

      final validatedCollections =
          _validateBackupCollections(
        envelope.collections,
      );

      var insertedRecordCount = 0;
      var updatedRecordCount = 0;

      for (final collectionEntry
          in validatedCollections.entries) {
        for (final record in collectionEntry.value) {
          final id = record['id'] as String;

          final existingRecord =
              await _localDatabaseClient.readById(
            collection: collectionEntry.key,
            id: id,
          );

          if (existingRecord == null) {
            insertedRecordCount++;
          } else {
            updatedRecordCount++;
          }
        }
      }

      await _localDatabaseClient.upsertAll(
        collections: validatedCollections,
      );

      return DataBackupImportResult(
        status: DataBackupImportStatus.completed,
        collectionCount: validatedCollections.length,
        insertedRecordCount: insertedRecordCount,
        updatedRecordCount: updatedRecordCount,
      );
    } on DataBackupFailure {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ImportDataFailure(error),
        stackTrace,
      );
    }
  }

  /// Returns the date of the last completed backup.
  Future<DateTime?> fetchLastBackupAt() async {
    try {
      return await _storage.fetchLastBackupAt();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        GetLastBackupFailure(error),
        stackTrace,
      );
    }
  }

  /// Returns the number of complete days since the last successful backup.
  ///
  /// This method is retained for compatibility. It returns 999 when the user
  /// has never successfully completed a backup.
  Future<int> getDaysSinceLastBackup() async {
    try {
      return await _storage.fetchLastBackupTimestamp();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        GetDaysSinceLastBackupFailure(error),
        stackTrace,
      );
    }
  }

  Map<String, List<Map<String, dynamic>>>
  _validateBackupCollections(
    Map<String, List<Map<String, dynamic>>> collections,
  ) {
    final validated =
        <String, List<Map<String, dynamic>>>{};

    for (final collectionEntry in collections.entries) {
      final collection = collectionEntry.key.trim();

      if (!_collectionsToBackup.contains(collection)) {
        throw UnsupportedBackupCollectionFailure(
          collection: collection,
        );
      }

      final records = <Map<String, dynamic>>[];
      final encounteredIds = <String>{};

      for (
        var index = 0;
        index < collectionEntry.value.length;
        index++
      ) {
        final sourceRecord = collectionEntry.value[index];

        final id = sourceRecord['id']?.toString().trim();

        if (id == null || id.isEmpty) {
          throw InvalidBackupFileFailure(
            FormatException(
              'Record $index in collection "$collection" '
              'does not contain a valid "id".',
            ),
          );
        }

        if (!encounteredIds.add(id)) {
          throw InvalidBackupFileFailure(
            FormatException(
              'Collection "$collection" contains duplicate '
              'record ID "$id".',
            ),
          );
        }

        records.add(
          <String, dynamic>{
            ...sourceRecord,
            'id': id,
          },
        );
      }

      validated[collection] =
          List<Map<String, dynamic>>.unmodifiable(
        records,
      );
    }

    return Map<String, List<Map<String, dynamic>>>.unmodifiable(
      validated,
    );
  }

  void _validatePassphrase(String passphrase) {
    if (passphrase.trim().isEmpty) {
      throw const InvalidBackupFileFailure(
        FormatException(
          'The backup passphrase cannot be empty.',
        ),
      );
    }
  }

  String _createBackupFileName(DateTime createdAt) {
    final utc = createdAt.toUtc();

    final year = utc.year.toString().padLeft(4, '0');
    final month = utc.month.toString().padLeft(2, '0');
    final day = utc.day.toString().padLeft(2, '0');
    final hour = utc.hour.toString().padLeft(2, '0');
    final minute = utc.minute.toString().padLeft(2, '0');
    final second = utc.second.toString().padLeft(2, '0');

    return 'app_backup_'
        '$year$month$day'
        '_$hour$minute$second'
        'Z.$backupFileExtension';
  }

  static Set<String> _normalizeCollections(
    Set<String> collections,
  ) {
    if (collections.isEmpty) {
      throw ArgumentError.value(
        collections,
        'collectionsToBackup',
        'At least one backup collection is required.',
      );
    }

    final normalized = collections
        .map((collection) => collection.trim())
        .toSet();

    if (normalized.any((collection) => collection.isEmpty)) {
      throw ArgumentError.value(
        collections,
        'collectionsToBackup',
        'Backup collection names cannot be empty.',
      );
    }

    return Set<String>.unmodifiable(normalized);
  }
}