import 'dart:convert';
import 'package:local_database_client/local_database_client.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// {@template sqlite_local_database_client}
/// A SQLite implementation of [LocalDatabaseClient].
/// Uses a generic key-value document table approach to store domain-agnostic data.
/// {@endtemplate}
class SqliteLocalDatabaseClient implements LocalDatabaseClient {
  SqliteLocalDatabaseClient({
    DatabaseFactory? databaseFactory,
    String databaseName = 'app_data.db',
  }) : _databaseFactory = databaseFactory,
       _databaseName = databaseName;

  final DatabaseFactory? _databaseFactory;
  final String _databaseName;

  Database? _database;
  Future<void>? _initialization;

  /// Helper to ensure the database is initialized before any operations occur.
  Database _getDatabase() {
    if (_database == null) {
      throw StateError('Database not initialized. Call initialize() first.');
    }
    return _database!;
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
    if (_database != null) {
      return;
    }

    try {
      final factory = _databaseFactory;

      if (factory == null) {
        final databaseDirectory = await getDatabasesPath();
        final databasePath = join(databaseDirectory, _databaseName);

        _database = await openDatabase(
          databasePath,
          version: 1,
          onCreate: _createDatabase,
        );

        return;
      }

      _database = await factory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(version: 1, onCreate: _createDatabase),
      );
    } catch (error, stackTrace) {
      _database = null;
      _initialization = null;

      Error.throwWithStackTrace(InitializeDatabaseFailure(error), stackTrace);
    }
  }

  Future<void> _createDatabase(Database database, int version) async {
    await database.execute('''
    CREATE TABLE generic_documents (
      collection_name TEXT NOT NULL,
      id TEXT NOT NULL,
      data TEXT NOT NULL,
      PRIMARY KEY (collection_name, id)
    )
    ''');
  }

  @override
  Future<void> insert({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      final db = _getDatabase();
      final normalizedCollection = collection.trim();
      final normalizedId = data['id']?.toString().trim();

      if (normalizedCollection.isEmpty) {
        throw ArgumentError('The collection name cannot be empty.');
      }

      if (normalizedId == null || normalizedId.isEmpty) {
        throw ArgumentError('The data Map must contain a non-empty "id" key.');
      }

      final storedData = <String, dynamic>{...data, 'id': normalizedId};

      await db.insert('generic_documents', <String, Object?>{
        'collection_name': normalizedCollection,
        'id': normalizedId,
        'data': jsonEncode(storedData),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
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
      final db = _getDatabase();

      final results = await db.query(
        'generic_documents',
        where: 'collection_name = ? AND id = ?',
        whereArgs: [collection, id],
        limit: 1,
      );

      if (results.isEmpty) {
        return null;
      }

      final dataString = results.first['data'] as String;
      final decoded = jsonDecode(dataString);

      if (decoded is! Map) {
        throw const FormatException(
          'The stored document is not a JSON object.',
        );
      }

      return Map<String, dynamic>.from(decoded);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ReadRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> readAll({
    required String collection,
  }) async {
    try {
      final db = _getDatabase();

      final results = await db.query(
        'generic_documents',
        where: 'collection_name = ?',
        whereArgs: [collection],
      );

      return List<Map<String, dynamic>>.unmodifiable(
        results.map((row) {
          final dataString = row['data'] as String;
          final decoded = jsonDecode(dataString);

          if (decoded is! Map) {
            throw const FormatException(
              'The stored document is not a JSON object.',
            );
          }

          return Map<String, dynamic>.from(decoded);
        }),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ReadRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<void> update({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    try {
      final db = _getDatabase();
      final normalizedCollection = collection.trim();
      final normalizedId = id.trim();

      if (normalizedCollection.isEmpty) {
        throw ArgumentError('The collection name cannot be empty.');
      }

      if (normalizedId.isEmpty) {
        throw ArgumentError('The record identifier cannot be empty.');
      }

      final updatedData = <String, dynamic>{...data, 'id': normalizedId};

      final affectedRows = await db.update(
        'generic_documents',
        <String, Object?>{'data': jsonEncode(updatedData)},
        where: 'collection_name = ? AND id = ?',
        whereArgs: <Object?>[normalizedCollection, normalizedId],
      );

      if (affectedRows != 1) {
        throw StateError(
          'Cannot update "$normalizedCollection/$normalizedId". '
          'Expected one existing record but updated $affectedRows records.',
        );
      }
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(UpdateRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<void> delete({required String collection, required String id}) async {
    try {
      final db = _getDatabase();

      await db.delete(
        'generic_documents',
        where: 'collection_name = ? AND id = ?',
        whereArgs: [collection, id],
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(DeleteRecordFailure(error), stackTrace);
    }
  }

  @override
  Future<void> upsertAll({
    required Map<String, List<Map<String, dynamic>>> collections,
  }) async {
    try {
      final database = _getDatabase();

      final preparedRecords = _prepareRecordsForBulkUpsert(collections);

      if (preparedRecords.isEmpty) {
        return;
      }

      await database.transaction((transaction) async {
        for (final record in preparedRecords) {
          await transaction.insert('generic_documents', <String, Object?>{
            'collection_name': record.collection,
            'id': record.id,
            'data': record.encodedData,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(UpsertRecordsFailure(error), stackTrace);
    }
  }

  List<_SqlitePreparedRecord> _prepareRecordsForBulkUpsert(
    Map<String, List<Map<String, dynamic>>> collections,
  ) {
    final records = <_SqlitePreparedRecord>[];
    final encounteredKeys = <String>{};

    for (final collectionEntry in collections.entries) {
      final collection = collectionEntry.key.trim();

      if (collection.isEmpty) {
        throw ArgumentError.value(
          collectionEntry.key,
          'collections',
          'A collection name cannot be empty.',
        );
      }

      for (var index = 0; index < collectionEntry.value.length; index++) {
        final sourceData = collectionEntry.value[index];
        final id = sourceData['id']?.toString().trim();

        if (id == null || id.isEmpty) {
          throw FormatException(
            'Record $index in collection "$collection" '
            'does not contain a non-empty "id".',
          );
        }

        final recordKey = _createBulkRecordKey(collection: collection, id: id);

        if (!encounteredKeys.add(recordKey)) {
          throw FormatException(
            'The restore data contains duplicate record '
            '"$collection/$id".',
          );
        }

        final normalizedData = <String, dynamic>{...sourceData, 'id': id};

        final encodedData = jsonEncode(normalizedData);

        records.add(
          _SqlitePreparedRecord(
            collection: collection,
            id: id,
            encodedData: encodedData,
          ),
        );
      }
    }

    return List<_SqlitePreparedRecord>.unmodifiable(records);
  }

  String _createBulkRecordKey({
    required String collection,
    required String id,
  }) {
    return '${collection.length}:$collection:${id.length}:$id';
  }

  /// Closes the current database connection.
  ///
  /// Calling this method more than once is safe.
  Future<void> close() async {
    final database = _database;

    if (database == null) {
      return;
    }

    _database = null;
    _initialization = null;
    await database.close();
  }
}

final class _SqlitePreparedRecord {
  const _SqlitePreparedRecord({
    required this.collection,
    required this.id,
    required this.encodedData,
  });

  final String collection;
  final String id;
  final String encodedData;
}
