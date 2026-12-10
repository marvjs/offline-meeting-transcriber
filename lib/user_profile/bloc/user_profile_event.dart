part of 'user_profile_bloc.dart';

sealed class UserProfileEvent extends Equatable {
  const UserProfileEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class UserProfileUpdated extends UserProfileEvent {
  const UserProfileUpdated(this.user);

  final User user;

  @override
  List<Object?> get props => <Object?>[user];
}

final class UserProfileContactSupportRequested
    extends UserProfileEvent {
  const UserProfileContactSupportRequested();
}

final class FetchNotificationsEnabled
    extends UserProfileEvent {
  const FetchNotificationsEnabled();
}

final class ToggleNotifications extends UserProfileEvent {
  const ToggleNotifications();
}

/// Requests creation of an encrypted backup.
///
/// The passphrase is used only for this operation. It is not stored in the
/// BLoC state.
final class UserProfileBackupRequested
    extends UserProfileEvent {
  const UserProfileBackupRequested({
    required this.passphrase,
  });

  final String passphrase;

  @override
  List<Object?> get props => <Object?>[passphrase];
}

/// Requests restoration of an encrypted backup.
///
/// The passphrase is used only for this operation. It is not stored in the
/// BLoC state.
final class UserProfileRestoreRequested
    extends UserProfileEvent {
  const UserProfileRestoreRequested({
    required this.passphrase,
  });

  final String passphrase;

  @override
  List<Object?> get props => <Object?>[passphrase];
}