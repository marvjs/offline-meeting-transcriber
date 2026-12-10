import 'dart:convert';

import 'package:local_database_client/local_database_client.dart';

/// {@template fake_local_database_client}
/// An in-memory implementation of [LocalDatabaseClient] for web, development,
/// and automated testing.
///
/// Data is destroyed when the process is restarted.
/// {@endtemplate}
final class FakeLocalDatabaseClient
    implements LocalDatabaseClient {
  /// {@macro fake_local_database_client}
  FakeLocalDatabaseClient();

  /// Collection name -> document ID -> document data.
  final Map<
    String,
    Map<String, Map<String, dynamic>>
  > _memoryDatabase =
      <String, Map<String, Map<String, dynamic>>>{};

  bool _initialized = false;

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<void> insert({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      _ensureInitialized();

      final normalizedCollection = _normalizeCollection(
        collection,
      );

      final normalizedId = _normalizeId(data['id']);

      final storedData = _prepareData(
        id: normalizedId,
        data: data,
      );

      _memoryDatabase.putIfAbsent(
        normalizedCollection,
        () => <String, Map<String, dynamic>>{},
      );

      // The production SQLite and Isar implementations both treat insert as
      // an upsert, so the fake must behave the same way.
      _memoryDatabase[normalizedCollection]![normalizedId] =
          storedData;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        InsertRecordFailure(error),
        stackTrace,
      );
    }
  }

  @override
  Future<Map<String, dynamic>?> readById({
    required String collection,
    required String id,
  }) async {
    try {
      _ensureInitialized();

      final normalizedCollection = _normalizeCollection(
        collection,
      );

      final normalizedId = _normalizeId(id);

      final storedData =
          _memoryDatabase[normalizedCollection]?[normalizedId];

      if (storedData == null) {
        return null;
      }

      return _copyDocument(storedData);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ReadRecordFailure(error),
        stackTrace,
      );
    }
  }

  @override
  Future<List<Map<String, dynamic>>> readAll({
    required String collection,
  }) async {
    try {
      _ensureInitialized();

      final normalizedCollection = _normalizeCollection(
        collection,
      );

      final collectionData =
          _memoryDatabase[normalizedCollection];

      if (collectionData == null) {
        return const <Map<String, dynamic>>[];
      }

      return List<Map<String, dynamic>>.unmodifiable(
        collectionData.values.map(_copyDocument),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ReadRecordFailure(error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> update({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    try {
      _ensureInitialized();

      final normalizedCollection = _normalizeCollection(
        collection,
      );

      final normalizedId = _normalizeId(id);

      final collectionData =
          _memoryDatabase[normalizedCollection];

      if (collectionData == null ||
          !collectionData.containsKey(normalizedId)) {
        throw StateError(
          'Cannot update '
          '"$normalizedCollection/$normalizedId" because '
          'the record does not exist.',
        );
      }

      collectionData[normalizedId] = _prepareData(
        id: normalizedId,
        data: data,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        UpdateRecordFailure(error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> delete({
    required String collection,
    required String id,
  }) async {
    try {
      _ensureInitialized();

      final normalizedCollection = _normalizeCollection(
        collection,
      );

      final normalizedId = _normalizeId(id);

      _memoryDatabase[normalizedCollection]?.remove(
        normalizedId,
      );

      if (_memoryDatabase[normalizedCollection]?.isEmpty ??
          false) {
        _memoryDatabase.remove(normalizedCollection);
      }
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        DeleteRecordFailure(error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> upsertAll({
    required Map<
      String,
      List<Map<String, dynamic>>
    > collections,
  }) async {
    try {
      _ensureInitialized();

      // Validate and prepare everything before modifying the live database.
      // This provides fake transactional behavior.
      final preparedCollections = _prepareBulkUpsert(
        collections,
      );

      if (preparedCollections.isEmpty) {
        return;
      }

      // Work against a complete independent copy. If anything unexpectedly
      // fails during application, the live database remains untouched.
      final stagedDatabase = _copyDatabase(
        _memoryDatabase,
      );

      for (final collectionEntry
          in preparedCollections.entries) {
        final collectionData = stagedDatabase.putIfAbsent(
          collectionEntry.key,
          () => <String, Map<String, dynamic>>{},
        );

        for (final documentEntry
            in collectionEntry.value.entries) {
          collectionData[documentEntry.key] =
              _copyDocument(documentEntry.value);
        }
      }

      _memoryDatabase
        ..clear()
        ..addAll(stagedDatabase);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        UpsertRecordsFailure(error),
        stackTrace,
      );
    }
  }

  Map<
    String,
    Map<String, Map<String, dynamic>>
  > _prepareBulkUpsert(
    Map<String, List<Map<String, dynamic>>> collections,
  ) {
    final preparedCollections = <
      String,
      Map<String, Map<String, dynamic>>
    >{};

    final encounteredKeys = <String>{};

    for (final collectionEntry in collections.entries) {
      final normalizedCollection = _normalizeCollection(
        collectionEntry.key,
      );

      final preparedDocuments =
          preparedCollections.putIfAbsent(
        normalizedCollection,
        () => <String, Map<String, dynamic>>{},
      );

      for (
        var index = 0;
        index < collectionEntry.value.length;
        index++
      ) {
        final sourceData = collectionEntry.value[index];
        final normalizedId = _normalizeId(
          sourceData['id'],
        );

        final recordKey = _createCompositeKey(
          collection: normalizedCollection,
          id: normalizedId,
        );

        if (!encounteredKeys.add(recordKey)) {
          throw FormatException(
            'The restore data contains duplicate record '
            '"$normalizedCollection/$normalizedId".',
          );
        }

        preparedDocuments[normalizedId] = _prepareData(
          id: normalizedId,
          data: sourceData,
        );
      }
    }

    return preparedCollections;
  }

  Map<String, dynamic> _prepareData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final preparedData = <String, dynamic>{
      ...data,
      'id': id,
    };

    // Confirm that the value can be represented by the production clients,
    // which store documents as JSON.
    jsonEncode(preparedData);

    return _copyDocument(preparedData);
  }

  Map<String, dynamic> _copyDocument(
    Map<String, dynamic> document,
  ) {
    // JSON round-tripping creates a deep copy and enforces the same
    // JSON-compatible values required by SQLite and Isar.
    final encoded = jsonEncode(document);
    final decoded = jsonDecode(encoded);

    if (decoded is! Map) {
      throw const FormatException(
        'The document is not a JSON object.',
      );
    }

    return Map<String, dynamic>.from(decoded);
  }

  Map<
    String,
    Map<String, Map<String, dynamic>>
  > _copyDatabase(
    Map<
      String,
      Map<String, Map<String, dynamic>>
    >
    source,
  ) {
    return source.map(
      (collection, documents) => MapEntry(
        collection,
        documents.map(
          (id, document) => MapEntry(
            id,
            _copyDocument(document),
          ),
        ),
      ),
    );
  }

  String _normalizeCollection(String collection) {
    final normalized = collection.trim();

    if (normalized.isEmpty) {
      throw ArgumentError.value(
        collection,
        'collection',
        'The collection name cannot be empty.',
      );
    }

    return normalized;
  }

  String _normalizeId(Object? id) {
    final normalized = id?.toString().trim();

    if (normalized == null || normalized.isEmpty) {
      throw ArgumentError(
        'The data Map must contain a non-empty "id" key.',
      );
    }

    return normalized;
  }

  String _createCompositeKey({
    required String collection,
    required String id,
  }) {
    return '${collection.length}:$collection:'
        '${id.length}:$id';
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        'Fake database is not initialized. '
        'Call initialize() first.',
      );
    }
  }
}