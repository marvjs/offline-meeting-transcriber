# AI Usage Guide: Local Database Client

## Context
This package (`local_database_client`) defines the abstract interface and failure states for the application's local database. This app operates on a **Zero-Cost Edge Infrastructure** architecture. Data lives exclusively on the user's device. 

This client acts as a **Domain-Agnostic NoSQL Document Store**. It does not know what a User, Note, or Subscription is. It only understands Strings (`collection` names) and JSON/Maps (`data`).

## Strict Architectural Rules for AI Agents

When generating Repositories or Blocs that interact with local data, you **MUST** adhere to the following rules:

### 1. Never Inject Concrete Implementations
A Repository MUST depend on the abstract `LocalDatabaseClient` from this package. NEVER import `sqlite_local_database_client` or `isar_local_database_client` into a repository.

### 2. JSON Serialization is the Repository's Job
The Client only accepts `Map<String, dynamic>`. The Repository MUST serialize domain models to JSON before passing them to the Client, and deserialize them back to domain models when reading.

### 3. The `id` Key is Mandatory
When calling `insert` or `update`, the `Map<String, dynamic>` passed to the `data` parameter **MUST** contain a valid, unique `id` key (e.g., `data['id']`). The client relies on this key for indexing.

### 4. Strict Error Handling
The Client will throw subclasses of `LocalDatabaseFailure` (e.g., `InsertRecordFailure`, `ReadRecordFailure`). 
The Repository MUST catch these specific exceptions and wrap/throw them as Domain-Specific Failures (e.g., `FeatureInsertFailure`), passing the original error and stack trace.

---

## Available Client Methods

The `LocalDatabaseClient` interface exposes the following methods. The AI must strictly use these signatures when generating code:

```dart
/// Initializes the database engine. Must be called before any other operations.
Future<void> initialize();

/// Inserts a new record. [data] MUST contain a valid 'id' key.
Future<void> insert({
  required String collection, 
  required Map<String, dynamic> data,
});

/// Reads a single record by its [id] from the specified [collection]. 
/// Returns null if the record does not exist.
Future<Map<String, dynamic>?> readById({
  required String collection, 
  required String id,
});

/// Reads all records from the specified [collection].
Future<List<Map<String, dynamic>>> readAll({
  required String collection,
});

/// Updates an existing record. [id] specifies the target, and [data] represents the new JSON payload.
Future<void> update({
  required String collection, 
  required String id, 
  required Map<String, dynamic> data,
});

/// Deletes a record by its [id] from the specified [collection].
Future<void> delete({
  required String collection, 
  required String id,
});

---

## Standard Implementation Pattern

When asked to generate a Repository using this client, use the following template as your strict standard:

```dart
import 'package:equatable/equatable.dart';
import 'package:local_database_client/local_database_client.dart';

// 1. Define Domain Failures
abstract class FeatureFailure with EquatableMixin implements Exception {
  const FeatureFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class CreateFeatureFailure extends FeatureFailure {
  const CreateFeatureFailure(super.error);
}

class FetchFeatureFailure extends FeatureFailure {
  const FetchFeatureFailure(super.error);
}

// 2. Define the Repository
class FeatureRepository {
  FeatureRepository({
    required LocalDatabaseClient localDatabaseClient,
  }) : _localDatabaseClient = localDatabaseClient;

  final LocalDatabaseClient _localDatabaseClient;
  static const _collectionName = 'feature_items';

  Future<void> createItem(FeatureModel item) async {
    try {
      await _localDatabaseClient.insert(
        collection: _collectionName,
        data: item.toJson(), // MUST contain an 'id' key
      );
    } on LocalDatabaseFailure catch (error, stackTrace) {
      // Catch client-specific failures and throw domain failures
      Error.throwWithStackTrace(CreateFeatureFailure(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(CreateFeatureFailure(error), stackTrace);
    }
  }

  Future<List<FeatureModel>> fetchItems() async {
    try {
      final rawData = await _localDatabaseClient.readAll(
        collection: _collectionName,
      );
      
      return rawData.map((json) => FeatureModel.fromJson(json)).toList();
    } on LocalDatabaseFailure catch (error, stackTrace) {
      Error.throwWithStackTrace(FetchFeatureFailure(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(FetchFeatureFailure(error), stackTrace);
    }
  }
}