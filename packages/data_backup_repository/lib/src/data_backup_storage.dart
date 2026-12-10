import 'package:storage/storage.dart';

/// Keys used by [DataBackupStorage].
abstract final class DataBackupStorageKeys {
  static const lastBackupTimestamp =
      '__last_backup_timestamp_key__';
}

/// Stores metadata related to data backups.
final class DataBackupStorage {
  const DataBackupStorage({
    required Storage storage,
  }) : _storage = storage;

  final Storage _storage;

  /// Stores the date when the platform reported a completed backup share.
  Future<void> setLastBackupAt({
    required DateTime value,
  }) {
    return _storage.write(
      key: DataBackupStorageKeys.lastBackupTimestamp,
      value: value
          .toUtc()
          .millisecondsSinceEpoch
          .toString(),
    );
  }

  /// Retained for compatibility with existing code.
  Future<void> setLastBackupTimestamp({
    required String value,
  }) {
    return _storage.write(
      key: DataBackupStorageKeys.lastBackupTimestamp,
      value: value,
    );
  }

  /// Returns the last successful backup time.
  ///
  /// Returns `null` when no successful backup has been recorded or the stored
  /// value is invalid.
  Future<DateTime?> fetchLastBackupAt() async {
    final storedValue = await _storage.read(
      key: DataBackupStorageKeys.lastBackupTimestamp,
    );

    if (storedValue == null) {
      return null;
    }

    final milliseconds = int.tryParse(storedValue);

    if (milliseconds == null || milliseconds <= 0) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(
      milliseconds,
      isUtc: true,
    );
  }

  /// Retained for compatibility with existing callers.
  ///
  /// Returns 999 when no successful backup has been recorded.
  Future<int> fetchLastBackupTimestamp() async {
    final lastBackupAt = await fetchLastBackupAt();

    if (lastBackupAt == null) {
      return 999;
    }

    final difference = DateTime.now()
        .toUtc()
        .difference(lastBackupAt);

    if (difference.isNegative) {
      return 0;
    }

    return difference.inDays;
  }
}