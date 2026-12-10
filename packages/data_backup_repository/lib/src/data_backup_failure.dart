import 'package:equatable/equatable.dart';

/// Base failure for data backup operations.
sealed class DataBackupFailure
    with EquatableMixin
    implements Exception {
  const DataBackupFailure(this.error);

  /// The underlying error.
  final Object error;

  @override
  List<Object> get props => <Object>[error];

  @override
  String toString() => '$runtimeType(error: $error)';
}

/// Thrown when data export fails.
final class ExportDataFailure extends DataBackupFailure {
  const ExportDataFailure(super.error);
}

/// Thrown when data import fails.
final class ImportDataFailure extends DataBackupFailure {
  const ImportDataFailure(super.error);
}

/// Thrown when stored backup information cannot be read.
final class GetLastBackupFailure extends DataBackupFailure {
  const GetLastBackupFailure(super.error);
}

/// Retained for compatibility with existing callers.
final class GetDaysSinceLastBackupFailure
    extends DataBackupFailure {
  const GetDaysSinceLastBackupFailure(super.error);
}

/// Thrown when a selected backup file is invalid.
final class InvalidBackupFileFailure
    extends DataBackupFailure {
  const InvalidBackupFileFailure(super.error);
}

/// Thrown when the backup contains a collection this application does not
/// allow for restoration.
final class UnsupportedBackupCollectionFailure
    extends DataBackupFailure {
  const UnsupportedBackupCollectionFailure({
    required this.collection,
  }) : super(
         'The backup contains unsupported collection "$collection".',
       );

  final String collection;

  @override
  List<Object> get props => <Object>[collection];
}