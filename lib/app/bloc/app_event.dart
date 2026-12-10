part of 'app_bloc.dart';

abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object> get props => [];
}

class AppUserChanged extends AppEvent {
  const AppUserChanged(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}

class AppOnboardingCompleted extends AppEvent {
  const AppOnboardingCompleted();
}

class AppOpened extends AppEvent {
  const AppOpened();
}

class AppResumed extends AppEvent {
  const AppResumed();
}

class AppBackgrounded extends AppEvent {
  const AppBackgrounded();
}

class AppBackupReminderDismissed extends AppEvent {
  const AppBackupReminderDismissed();
}

class AppConfigLoaded extends AppEvent {
  const AppConfigLoaded();
}

class AppDeepLinkReceived extends AppEvent {
  const AppDeepLinkReceived(this.uri);

  final Uri uri;

  @override
  List<Object> get props => [uri];
}

class AppDeepLinkHandled extends AppEvent {
  const AppDeepLinkHandled();
}

class AppNetworkStateChanged extends AppEvent {
  const AppNetworkStateChanged(this.isOffline);
  final bool isOffline;
  @override
  List<Object> get props => [isOffline];
}
