import 'dart:convert';

import 'package:isar/isar.dart';
import 'package:isar_local_database_client/isar_local_database_client.dart';
import 'package:local_database_client/local_database_client.dart';
import 'package:path_provider/path_provider.dart';

/// Resolves the directory where the Isar database should be stored.
typedef IsarDirectoryProvider = Future<String> Function();

/// An Isar implementation of [LocalDatabaseClient].
///
/// Documents are serialized to JSON to keep this client domain-agnostic.
class IsarLocalDatabaseClient implements LocalDatabaseClient {
  IsarLocalDatabaseClient({
    IsarDirectoryProvider? directoryProvider,
    String databaseName = 'offline_meeting_transcriber',
  }) : _directoryProvider = directoryProvider ?? _defaultDirectoryProvider,
       _databaseName = databaseName;

  final IsarDirectoryProvider _directoryProvider;
  final String _databaseName;

  Isar? _isar;
  Future<void>? _initialization;
  Isar _getDatabase() {
    final database = _isar;

    if (database == null) {
      throw StateError(
        'Isar database is not initialized. Call initialize() first.',
      );
    }

    return database;
  }

  static Future<String> _defaultDirectoryProvider() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  /// Generates an unambiguous key for a collection and document ID.
  ///
  /// Length prefixes avoid collisions such as:
  /// collection "users_contract", ID "123"
  /// collection "users", ID "contract_123"
  String _generateCompositeKey(String collection, String id) {
    return '${collection.length}:$collection:${id.length}:$id';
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
      throw ArgumentError('The data Map must contain a non-empty "id" key.');
    }

    return normalized;
  }

  Map<String, dynamic> _prepareData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return <String, dynamic>{...data, 'id': id};
  }

  GenericDocument _createDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) {
    return GenericDocument()
      ..compositeKey = _generateCompositeKey(collection, id)
      ..collectionName = collection
      ..documentId = id
      ..data = jsonEncode(data);
  }

  Map<String, dynamic> _decodeDocument(GenericDocument document) {
    final decoded = jsonDecode(document.data);

    if (decoded is! Map) {
      throw const FormatException('The stored document is not a JSON object.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  @override
  Future<void> initialize() {
    final existingInitialization = _initialization;

    if (existingInitialization != null) {
      return existingInitialization;
    }

    final initialization = _initializeDatabase();
    _initialization = initialization;

    return initialization;
  }

  Future<void> _initializeDatabase() async {
    if (_isar != null) {
      return;
    }

    try {
      final directoryPath = await _directoryProvider();

      if (directoryPath.trim().isEmpty) {
        throw StateError('The Isar database directory cannot be empty.');
      }

      if (_databaseName.trim().isEmpty) {
        throw StateError('The Isar database name cannot be empty.');
      }

      _isar = await Isar.open(
        <CollectionSchema>[GenericDocumentSchema],
        directory: directoryPath,
        name: _databaseName,
      );
    } catch (error, stackTrace) {
      _initialization = null;
      _isar = null;

      Error.throwWithStackTrace(InitializeDatabaseFailure(error), stackTrace);
    }
  }

  /// Inserts a document or replaces an existing document having the same
  /// collection and domain ID.
  ///
  /// This deliberately behaves as an upsert.
  @override
  Future<void> insert({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      final isar = _getDatabase();
      final normalizedCollection = _normalizeCollection(collection);
      final id = _normalizeId(data['id']);

      final storedData = _prepareData(id: id, data: data);

      final document = _createDocument(
        collection: normalizedCollection,
        id: id,
        data: storedData,
      );

      await isar.writeTxn(() async {
        await isar.genericDocuments.put(document);
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(InsertRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<Map<String, dynamic>?> readById({
    required String collection,
    required String id,
  }) async {
    try {
      final isar = _getDatabase();
      final normalizedCollection = _normalizeCollection(collection);
      final normalizedId = _normalizeId(id);

      final compositeKey = _generateCompositeKey(
        normalizedCollection,
        normalizedId,
      );

      final document = await isar.genericDocuments
          .where()
          .compositeKeyEqualTo(compositeKey)
          .findFirst();

      if (document == null) {
        return null;
      }

      return _decodeDocument(document);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ReadRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> readAll({
    required String collection,
  }) async {
    try {
      final isar = _getDatabase();
      final normalizedCollection = _normalizeCollection(collection);

      final documents = await isar.genericDocuments
          .filter()
          .collectionNameEqualTo(normalizedCollection)
          .findAll();

      return List<Map<String, dynamic>>.unmodifiable(
        documents.map(_decodeDocument),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ReadRecordFailure(error), stackTrace);
    }
  }

  /// Updates an existing document.
  ///
  /// Unlike [insert], this method fails if the document does not exist.
  @override
  Future<void> update({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    try {
      final isar = _getDatabase();
      final normalizedCollection = _normalizeCollection(collection);
      final normalizedId = _normalizeId(id);

      final compositeKey = _generateCompositeKey(
        normalizedCollection,
        normalizedId,
      );

      final existingDocument = await isar.genericDocuments
          .where()
          .compositeKeyEqualTo(compositeKey)
          .findFirst();

      if (existingDocument == null) {
        throw StateError(
          'Cannot update "$normalizedCollection/$normalizedId" because '
          'the record does not exist.',
        );
      }

      final storedData = _prepareData(id: normalizedId, data: data);

      existingDocument
        ..compositeKey = compositeKey
        ..collectionName = normalizedCollection
        ..documentId = normalizedId
        ..data = jsonEncode(storedData);

      await isar.writeTxn(() async {
        await isar.genericDocuments.put(existingDocument);
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(UpdateRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<void> delete({required String collection, required String id}) async {
    try {
      final isar = _getDatabase();
      final normalizedCollection = _normalizeCollection(collection);
      final normalizedId = _normalizeId(id);

      final compositeKey = _generateCompositeKey(
        normalizedCollection,
        normalizedId,
      );

      await isar.writeTxn(() async {
        await isar.genericDocuments
            .where()
            .compositeKeyEqualTo(compositeKey)
            .deleteAll();
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(DeleteRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<void> upsertAll({
    required Map<String, List<Map<String, dynamic>>> collections,
  }) async {
    try {
      final isar = _getDatabase();

      final documents = _prepareDocumentsForBulkUpsert(collections);

      if (documents.isEmpty) {
        return;
      }

      await isar.writeTxn(() async {
        await isar.genericDocuments.putAll(documents);
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(UpsertRecordsFailure(error), stackTrace);
    }
  }

  List<GenericDocument> _prepareDocumentsForBulkUpsert(
    Map<String, List<Map<String, dynamic>>> collections,
  ) {
    final documents = <GenericDocument>[];
    final encounteredKeys = <String>{};

    for (final collectionEntry in collections.entries) {
      final collection = _normalizeCollection(collectionEntry.key);

      for (var index = 0; index < collectionEntry.value.length; index++) {
        final sourceData = collectionEntry.value[index];

        final id = _normalizeId(sourceData['id']);

        final compositeKey = _generateCompositeKey(collection, id);

        if (!encounteredKeys.add(compositeKey)) {
          throw FormatException(
            'The restore data contains duplicate record '
            '"$collection/$id".',
          );
        }

        final storedData = _prepareData(id: id, data: sourceData);

        // Encode before opening the Isar write transaction. This ensures that
        // serialization failures cannot occur after writes have started.
        final encodedData = jsonEncode(storedData);

        final document = GenericDocument()
          ..compositeKey = compositeKey
          ..collectionName = collection
          ..documentId = id
          ..data = encodedData;

        documents.add(document);
      }
    }

    return List<GenericDocument>.unmodifiable(documents);
  }

  /// Closes the Isar instance.
  ///
  /// When [deleteFromDisk] is true, all data for this Isar instance is removed.
  Future<void> close({bool deleteFromDisk = false}) async {
    final isar = _isar;

    if (isar == null) {
      return;
    }

    _isar = null;
    _initialization = null;

    await isar.close(deleteFromDisk: deleteFromDisk);
  }
}
