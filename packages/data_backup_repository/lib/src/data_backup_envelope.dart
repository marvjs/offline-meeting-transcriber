import 'dart:convert';
import 'dart:typed_data';

/// The latest backup format supported by this application.
const int currentDataBackupFormatVersion = 1;

/// {@template data_backup_envelope}
/// A versioned, unencrypted representation of application backup data.
///
/// This envelope is serialized to UTF-8 JSON before being encrypted.
/// {@endtemplate}
final class DataBackupEnvelope {
  /// {@macro data_backup_envelope}
  const DataBackupEnvelope({
    required this.formatVersion,
    required this.createdAt,
    required this.collections,
  });

  /// Creates a new backup envelope using the current format version.
  factory DataBackupEnvelope.create({
    required DateTime createdAt,
    required Map<String, List<Map<String, dynamic>>> collections,
  }) {
    return DataBackupEnvelope(
      formatVersion: currentDataBackupFormatVersion,
      createdAt: createdAt.toUtc(),
      collections: _copyCollections(collections),
    );
  }

  /// Creates a backup envelope from a decoded JSON object.
  factory DataBackupEnvelope.fromJson(Map<String, dynamic> json) {
    final formatVersionValue = json['format_version'];
    final createdAtValue = json['created_at'];
    final collectionsValue = json['collections'];

    if (formatVersionValue is! int) {
      throw const FormatException('Backup format_version must be an integer.');
    }

    if (formatVersionValue < 1) {
      throw const FormatException(
        'Backup format_version must be greater than zero.',
      );
    }

    if (formatVersionValue > currentDataBackupFormatVersion) {
      throw FormatException(
        'Backup format version $formatVersionValue is not supported. '
        'The latest supported version is '
        '$currentDataBackupFormatVersion.',
      );
    }

    if (createdAtValue is! String) {
      throw const FormatException('Backup created_at must be a string.');
    }

    final createdAt = DateTime.tryParse(createdAtValue);

    if (createdAt == null) {
      throw const FormatException('Backup created_at is not a valid date.');
    }

    if (collectionsValue is! Map) {
      throw const FormatException('Backup collections must be a JSON object.');
    }

    final collections = <String, List<Map<String, dynamic>>>{};

    for (final collectionEntry in collectionsValue.entries) {
      final collectionName = collectionEntry.key;

      if (collectionName is! String || collectionName.trim().isEmpty) {
        throw const FormatException(
          'Backup collection names must be non-empty strings.',
        );
      }

      final normalizedCollectionName = collectionName.trim();

      if (collections.containsKey(normalizedCollectionName)) {
        throw FormatException(
          'Backup contains duplicate collection '
          '"$normalizedCollectionName".',
        );
      }

      final recordsValue = collectionEntry.value;

      if (recordsValue is! List) {
        throw FormatException(
          'Backup collection "$normalizedCollectionName" '
          'must contain a list of records.',
        );
      }

      final records = <Map<String, dynamic>>[];

      for (var index = 0; index < recordsValue.length; index++) {
        final recordValue = recordsValue[index];

        if (recordValue is! Map) {
          throw FormatException(
            'Record $index in collection '
            '"$normalizedCollectionName" must be a JSON object.',
          );
        }

        try {
          records.add(Map<String, dynamic>.from(recordValue));
        } catch (error) {
          throw FormatException(
            'Record $index in collection '
            '"$normalizedCollectionName" contains invalid keys: '
            '$error',
          );
        }
      }

      collections[normalizedCollectionName] =
          List<Map<String, dynamic>>.unmodifiable(records);
    }

    return DataBackupEnvelope(
      formatVersion: formatVersionValue,
      createdAt: createdAt.toUtc(),
      collections: Map<String, List<Map<String, dynamic>>>.unmodifiable(
        collections,
      ),
    );
  }

  /// Creates a backup envelope from UTF-8 encoded JSON bytes.
  factory DataBackupEnvelope.fromUtf8Bytes(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException('The decrypted backup is empty.');
    }

    try {
      final jsonString = utf8.decode(bytes, allowMalformed: false);

      final decoded = jsonDecode(jsonString);

      if (decoded is! Map) {
        throw const FormatException('The backup root must be a JSON object.');
      }

      return DataBackupEnvelope.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException {
      rethrow;
    } catch (error) {
      throw FormatException(
        'The decrypted backup could not be decoded: $error',
      );
    }
  }

  /// The version of the backup data format.
  final int formatVersion;

  /// The UTC date and time when the backup was created.
  final DateTime createdAt;

  /// Records grouped by their logical collection names.
  final Map<String, List<Map<String, dynamic>>> collections;

  /// Total number of records in all collections.
  int get recordCount {
    var total = 0;

    for (final records in collections.values) {
      total += records.length;
    }

    return total;
  }

  /// Converts this envelope into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'format_version': formatVersion,
      'created_at': createdAt.toUtc().toIso8601String(),
      'collections': collections.map(
        (collectionName, records) => MapEntry(
          collectionName,
          records
              .map((record) => Map<String, dynamic>.from(record))
              .toList(growable: false),
        ),
      ),
    };
  }

  /// Serializes this envelope into UTF-8 encoded JSON bytes.
  Uint8List toUtf8Bytes() {
    try {
      final jsonString = jsonEncode(toJson());

      return Uint8List.fromList(utf8.encode(jsonString));
    } catch (error) {
      throw FormatException(
        'The backup data contains a value that cannot '
        'be encoded as JSON: $error',
      );
    }
  }

  static Map<String, List<Map<String, dynamic>>> _copyCollections(
    Map<String, List<Map<String, dynamic>>> source,
  ) {
    final copiedCollections = <String, List<Map<String, dynamic>>>{};

    for (final collectionEntry in source.entries) {
      final collectionName = collectionEntry.key.trim();

      if (collectionName.isEmpty) {
        throw const FormatException('Backup collection names cannot be empty.');
      }

      if (copiedCollections.containsKey(collectionName)) {
        throw FormatException(
          'Backup contains duplicate normalized collection '
          '"$collectionName".',
        );
      }

      final copiedRecords = <Map<String, dynamic>>[];

      for (var index = 0; index < collectionEntry.value.length; index++) {
        final sourceRecord = collectionEntry.value[index];

        final copiedRecord = Map<String, dynamic>.from(sourceRecord);

        // Verify the record can be serialized before any encryption or
        // platform sharing operation begins.
        try {
          jsonEncode(copiedRecord);
        } catch (error) {
          throw FormatException(
            'Record $index in collection "$collectionName" '
            'cannot be encoded as JSON: $error',
          );
        }

        copiedRecords.add(copiedRecord);
      }

      copiedCollections[collectionName] =
          List<Map<String, dynamic>>.unmodifiable(copiedRecords);
    }

    return Map<String, List<Map<String, dynamic>>>.unmodifiable(
      copiedCollections,
    );
  }
}
