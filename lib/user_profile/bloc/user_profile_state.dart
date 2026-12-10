part of 'user_profile_bloc.dart';

enum UserProfileStatus {
  initial,

  fetchingNotificationsEnabled,
  fetchingNotificationsEnabledFailed,
  fetchingNotificationsEnabledSucceeded,

  togglingNotifications,
  togglingNotificationsFailed,
  togglingNotificationsSucceeded,

  userUpdated,

  backupInProgress,
  backupSucceeded,
  backupDismissed,
  backupUnavailable,
  backupFailed,

  restoreInProgress,
  restoreSucceeded,
  restoreCancelled,
  restoreFailed,
}

final class UserProfileState extends Equatable {
  const UserProfileState({
    required this.status,
    required this.user,
    this.notificationsEnabled = false,
    this.backupResult,
    this.restoreResult,
  });

  const UserProfileState.initial()
      : status = UserProfileStatus.initial,
        user = User.anonymous,
        notificationsEnabled = false,
        backupResult = null,
        restoreResult = null;

  final UserProfileStatus status;
  final bool notificationsEnabled;
  final User user;

  /// Details about the most recent completed backup operation.
  final DataBackupExportResult? backupResult;

  /// Details about the most recent completed restore operation.
  final DataBackupImportResult? restoreResult;

  /// Whether a backup or restore operation is currently running.
  bool get dataManagementInProgress {
    return status == UserProfileStatus.backupInProgress ||
        status == UserProfileStatus.restoreInProgress;
  }

  /// Whether the backup button should be disabled.
  bool get backupInProgress {
    return status == UserProfileStatus.backupInProgress;
  }

  /// Whether the restore button should be disabled.
  bool get restoreInProgress {
    return status == UserProfileStatus.restoreInProgress;
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        notificationsEnabled,
        user,
        backupResult,
        restoreResult,
      ];

  UserProfileState copyWith({
    UserProfileStatus? status,
    bool? notificationsEnabled,
    User? user,
    DataBackupExportResult? backupResult,
    DataBackupImportResult? restoreResult,
    bool clearBackupResult = false,
    bool clearRestoreResult = false,
  }) {
    return UserProfileState(
      status: status ?? this.status,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      user: user ?? this.user,
      backupResult: clearBackupResult
          ? null
          : backupResult ?? this.backupResult,
      restoreResult: clearRestoreResult
          ? null
          : restoreResult ?? this.restoreResult,
    );
  }
}