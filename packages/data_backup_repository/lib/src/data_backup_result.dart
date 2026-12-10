import 'package:equatable/equatable.dart';

/// Outcome of presenting an exported backup to the platform share sheet.
enum DataBackupExportStatus {
  completed,
  dismissed,
  unavailable,
}

/// Result of exporting application data.
final class DataBackupExportResult extends Equatable {
  const DataBackupExportResult({
    required this.status,
    required this.fileName,
    required this.createdAt,
    required this.collectionCount,
    required this.recordCount,
  });

  final DataBackupExportStatus status;
  final String fileName;
  final DateTime createdAt;
  final int collectionCount;
  final int recordCount;

  bool get completed {
    return status == DataBackupExportStatus.completed;
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        fileName,
        createdAt,
        collectionCount,
        recordCount,
      ];
}

/// Outcome of selecting and restoring a backup file.
enum DataBackupImportStatus {
  completed,
  cancelled,
}

/// Result of importing application data.
final class DataBackupImportResult extends Equatable {
  const DataBackupImportResult({
    required this.status,
    required this.collectionCount,
    required this.insertedRecordCount,
    required this.updatedRecordCount,
  });

  const DataBackupImportResult.cancelled()
      : status = DataBackupImportStatus.cancelled,
        collectionCount = 0,
        insertedRecordCount = 0,
        updatedRecordCount = 0;

  final DataBackupImportStatus status;
  final int collectionCount;
  final int insertedRecordCount;
  final int updatedRecordCount;

  bool get completed {
    return status == DataBackupImportStatus.completed;
  }

  int get restoredRecordCount {
    return insertedRecordCount + updatedRecordCount;
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        collectionCount,
        insertedRecordCount,
        updatedRecordCount,
      ];
}