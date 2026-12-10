import 'package:equatable/equatable.dart';

/// {@template local_database_failure}
/// A base failure class for local database operations.
/// {@endtemplate}
abstract class LocalDatabaseFailure
    with EquatableMixin
    implements Exception {
  const LocalDatabaseFailure(this.error);

  final Object error;

  @override
  List<Object> get props => <Object>[error];

  @override
  String toString() => '$runtimeType(error: $error)';
}

final class InitializeDatabaseFailure
    extends LocalDatabaseFailure {
  const InitializeDatabaseFailure(super.error);
}

final class InsertRecordFailure extends LocalDatabaseFailure {
  const InsertRecordFailure(super.error);
}

final class ReadRecordFailure extends LocalDatabaseFailure {
  const ReadRecordFailure(super.error);
}

final class UpdateRecordFailure extends LocalDatabaseFailure {
  const UpdateRecordFailure(super.error);
}

final class DeleteRecordFailure extends LocalDatabaseFailure {
  const DeleteRecordFailure(super.error);
}

final class UpsertRecordsFailure extends LocalDatabaseFailure {
  const UpsertRecordsFailure(super.error);
}

/// {@template local_database_client}
/// A domain-agnostic interface for local database operations.
///
/// Documents are represented as JSON-compatible maps and organized into
/// logical collections.
/// {@endtemplate}
abstract interface class LocalDatabaseClient {
  /// Initializes the database engine.
  Future<void> initialize();

  /// Inserts a record into [collection].
  ///
  /// Implementations may replace an existing record with the same ID.
  Future<void> insert({
    required String collection,
    required Map<String, dynamic> data,
  });

  /// Reads one record by [id] from [collection].
  Future<Map<String, dynamic>?> readById({
    required String collection,
    required String id,
  });

  /// Reads every record from [collection].
  Future<List<Map<String, dynamic>>> readAll({
    required String collection,
  });

  /// Updates an existing record.
  ///
  /// This operation fails if the record does not exist.
  Future<void> update({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  });

  /// Deletes a record from [collection].
  Future<void> delete({
    required String collection,
    required String id,
  });

  /// Atomically inserts or replaces all supplied records.
  ///
  /// Every map key is a logical collection name. Every record must contain
  /// a non-empty `id` field.
  ///
  /// Either every supplied record is written successfully or none of the
  /// records are written.
  ///
  /// Records already stored in the database but absent from [collections]
  /// are preserved.
  Future<void> upsertAll({
    required Map<String, List<Map<String, dynamic>>> collections,
  });
}