part of 'app_bloc.dart';

enum AppStatus {
  onboardingRequired(),
  authenticated(),
  unauthenticated(),
  maintenance(), 
  updateRequired();

  bool get isLoggedIn =>
      this == AppStatus.authenticated || this == AppStatus.onboardingRequired;
}

class AppState extends Equatable {
  const AppState({
    required this.status,
    this.user = User.anonymous,
    this.showSubscribeOverlay = false,
    this.showBackupReminder = false,
    this.deepLinkUri,
    this.isOffline = false, 
  });

  const AppState.authenticated(User user)
    : this(status: AppStatus.authenticated, user: user);

  const AppState.onboardingRequired(User user)
    : this(status: AppStatus.onboardingRequired, user: user);

  const AppState.unauthenticated({User user = User.anonymous})
    : this(status: AppStatus.unauthenticated, user: user);

  final AppStatus status;
  final User user;
  final bool showSubscribeOverlay;
  final bool showBackupReminder;
  final bool isOffline;
  final Uri? deepLinkUri;

  bool get isUserSubscribed => user.subscriptionPlan != SubscriptionPlan.none;

  @override
  List<Object?> get props => [
    status,
    user,
    showSubscribeOverlay,
    isUserSubscribed,
    showBackupReminder,
    deepLinkUri,
    isOffline
  ];

  AppState copyWith({
    AppStatus? status,
    User? user,
    bool? showSubscriptionOverlay,
    bool? showBackupReminder,
     Uri? deepLinkUri,
     bool clearDeepLink = false,
     bool? isOffline
  }) {
    return AppState(
      status: status ?? this.status,
      user: user ?? this.user,
      showSubscribeOverlay: showSubscriptionOverlay ?? this.showSubscribeOverlay,
      showBackupReminder: showBackupReminder ?? this.showBackupReminder,
      deepLinkUri: clearDeepLink ? null : (deepLinkUri ?? this.deepLinkUri),  
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
