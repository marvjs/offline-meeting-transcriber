import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:data_backup_repository/data_backup_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:user_repository/user_repository.dart';

part 'user_profile_event.dart';
part 'user_profile_state.dart';

class UserProfileBloc
    extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc({
    required UserRepository userRepository,
    required NotificationsRepository notificationsRepository,
    required DataBackupRepository dataBackupRepository,
  })  : _userRepository = userRepository,
        _notificationsRepository = notificationsRepository,
        _dataBackupRepository = dataBackupRepository,
        super(const UserProfileState.initial()) {
    on<UserProfileUpdated>(_onUserProfileUpdated);
    on<UserProfileContactSupportRequested>(
      _onContactSupportRequested,
    );
    on<FetchNotificationsEnabled>(
      _onFetchNotificationsEnabled,
    );
    on<ToggleNotifications>(_onToggleNotifications);
    on<UserProfileBackupRequested>(_onBackupRequested);
    on<UserProfileRestoreRequested>(_onRestoreRequested);

    _userSubscription = _userRepository.user
        .handleError(
          (Object error, StackTrace stackTrace) {
            addError(error, stackTrace);
          },
        )
        .listen(
          (user) {
            add(UserProfileUpdated(user));
          },
        );
  }

  final UserRepository _userRepository;
  final NotificationsRepository _notificationsRepository;
  final DataBackupRepository _dataBackupRepository;

  late final StreamSubscription<User> _userSubscription;

  void _onUserProfileUpdated(
    UserProfileUpdated event,
    Emitter<UserProfileState> emit,
  ) {
    emit(
      state.copyWith(
        user: event.user,
        status: UserProfileStatus.userUpdated,
      ),
    );
  }

  Future<void> _onContactSupportRequested(
    UserProfileContactSupportRequested event,
    Emitter<UserProfileState> emit,
  ) async {
    try {
      await _userRepository.openSupportEmail();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  Future<void> _onFetchNotificationsEnabled(
    FetchNotificationsEnabled event,
    Emitter<UserProfileState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          status:
              UserProfileStatus.fetchingNotificationsEnabled,
        ),
      );

      final enabled = await _notificationsRepository
          .fetchNotificationsEnabled();

      emit(
        state.copyWith(
          status: UserProfileStatus
              .fetchingNotificationsEnabledSucceeded,
          notificationsEnabled: enabled,
        ),
      );
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          status: UserProfileStatus
              .fetchingNotificationsEnabledFailed,
        ),
      );

      addError(error, stackTrace);
    }
  }

  Future<void> _onToggleNotifications(
    ToggleNotifications event,
    Emitter<UserProfileState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          status: UserProfileStatus.togglingNotifications,
        ),
      );

      final newValue = !state.notificationsEnabled;

      await _notificationsRepository.toggleNotifications(
        enable: newValue,
      );

      emit(
        state.copyWith(
          status: UserProfileStatus
              .togglingNotificationsSucceeded,
          notificationsEnabled: newValue,
        ),
      );
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          status:
              UserProfileStatus.togglingNotificationsFailed,
        ),
      );

      addError(error, stackTrace);
    }
  }

  Future<void> _onBackupRequested(
    UserProfileBackupRequested event,
    Emitter<UserProfileState> emit,
  ) async {
    if (state.dataManagementInProgress) {
      return;
    }

    try {
      emit(
        state.copyWith(
          status: UserProfileStatus.backupInProgress,
          clearBackupResult: true,
          clearRestoreResult: true,
        ),
      );

      final result = await _dataBackupRepository.exportData(
        passphrase: event.passphrase,
      );

      switch (result.status) {
        case DataBackupExportStatus.completed:
          emit(
            state.copyWith(
              status: UserProfileStatus.backupSucceeded,
              backupResult: result,
            ),
          );

        case DataBackupExportStatus.dismissed:
          emit(
            state.copyWith(
              status: UserProfileStatus.backupDismissed,
              backupResult: result,
            ),
          );

        case DataBackupExportStatus.unavailable:
          emit(
            state.copyWith(
              status: UserProfileStatus.backupUnavailable,
              backupResult: result,
            ),
          );
      }
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          status: UserProfileStatus.backupFailed,
          clearBackupResult: true,
        ),
      );

      addError(error, stackTrace);
    }
  }

  Future<void> _onRestoreRequested(
    UserProfileRestoreRequested event,
    Emitter<UserProfileState> emit,
  ) async {
    if (state.dataManagementInProgress) {
      return;
    }

    try {
      emit(
        state.copyWith(
          status: UserProfileStatus.restoreInProgress,
          clearBackupResult: true,
          clearRestoreResult: true,
        ),
      );

      final result = await _dataBackupRepository.importData(
        passphrase: event.passphrase,
      );

      switch (result.status) {
        case DataBackupImportStatus.completed:
          emit(
            state.copyWith(
              status: UserProfileStatus.restoreSucceeded,
              restoreResult: result,
            ),
          );

        case DataBackupImportStatus.cancelled:
          emit(
            state.copyWith(
              status: UserProfileStatus.restoreCancelled,
              restoreResult: result,
            ),
          );
      }
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          status: UserProfileStatus.restoreFailed,
          clearRestoreResult: true,
        ),
      );

      addError(error, stackTrace);
    }
  }

  @override
  Future<void> close() async {
    await _userSubscription.cancel();
    return super.close();
  }
}