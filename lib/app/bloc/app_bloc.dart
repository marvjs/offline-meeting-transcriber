import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:data_backup_repository/data_backup_repository.dart';
import 'package:deep_link_repository/deep_link_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:network_repository/network_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:package_info_client/package_info_client.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:remote_config_repository/remote_config_repository.dart';
import 'package:user_repository/user_repository.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc({
    required UserRepository userRepository,
    required NotificationsRepository notificationsRepository,
    required DataBackupRepository dataBackupRepository,
    required RemoteConfigRepository remoteConfigRepository,
    required PackageInfoClient packageInfoClient,
    required DeepLinkRepository deepLinkRepository,
    required NetworkRepository networkRepository,
    required bool hasCompletedOnboarding,
    required User user,
  }) : _userRepository = userRepository,
       _notificationsRepository = notificationsRepository,
       _dataBackupRepository = dataBackupRepository,
       _remoteConfigRepository = remoteConfigRepository,
       _packageInfoClient = packageInfoClient,
       _deepLinkRepository = deepLinkRepository,
       _networkRepository = networkRepository,
       super(
         !hasCompletedOnboarding
             ? AppState.onboardingRequired(user)
             : user.isAnonymous
             ? AppState.unauthenticated(user: user)
             : AppState.authenticated(user),
       ) {
    on<AppUserChanged>(_onUserChanged);
    on<AppOnboardingCompleted>(_onOnboardingCompleted);
    on<AppOpened>(_onAppOpened);
    on<AppResumed>(_onAppResumed);
    on<AppBackgrounded>(_onAppBackgrounded);
    on<AppBackupReminderDismissed>(_onBackupReminderDismissed);
    on<AppConfigLoaded>(_onAppConfigLoaded);
    on<AppDeepLinkReceived>(_onAppDeepLinkReceived);
    on<AppDeepLinkHandled>(_onAppDeepLinkHandled);
    on<AppNetworkStateChanged>(_onAppNetworkStateChanged);

    _configRefreshTimer = Timer.periodic(const Duration(minutes: 30), (_) {
      add(const AppConfigLoaded());
    });
    _userSubscription = _userRepository.user.listen(_userChanged);

    // Subscribe to the stream
    _deepLinkSubscription = _deepLinkRepository.deepLinkStream
        .handleError(addError)
        .listen((uri) => add(AppDeepLinkReceived(uri)));

    _networkRepository.isOnline.then((isOnline) {
      add(AppNetworkStateChanged(!isOnline));
    });

    _networkSubscription = _networkRepository.isOnlineStream.listen(
      (isOnline) => add(AppNetworkStateChanged(!isOnline)),
      onError: addError,
    );
  }

  /// The number of app opens after which the login overlay is shown
  /// for an unauthenticated user.
  static const _appOpenedCountForSubscriptionOverlay = 5;
  static const _appOpenedCountForBackupReminder = 20;

  /// The number of app opens after which the app review prompt is shown
  static const _appOpenedCountForReview = 4;
  Timer? _configRefreshTimer;
  final UserRepository _userRepository;
  final NotificationsRepository _notificationsRepository;
  final DataBackupRepository _dataBackupRepository;
  final PackageInfoClient _packageInfoClient;
  final RemoteConfigRepository _remoteConfigRepository;
  final DeepLinkRepository _deepLinkRepository;
  final NetworkRepository _networkRepository;

  late StreamSubscription<bool> _networkSubscription;
  late StreamSubscription<Uri> _deepLinkSubscription;
  late StreamSubscription<User> _userSubscription;

  void _userChanged(User user) => add(AppUserChanged(user));

  void _onUserChanged(AppUserChanged event, Emitter<AppState> emit) {
    final user = event.user;

    switch (state.status) {
      case AppStatus.onboardingRequired:
        // DO NOT change state if they are currently doing onboarding!
        return;
      case AppStatus.authenticated:
      case AppStatus.unauthenticated:
        return user.isAnonymous
            ? emit(AppState.unauthenticated(user: user))
            : emit(AppState.authenticated(user));
      case AppStatus.maintenance:
      case AppStatus.updateRequired:
        return;
    }
  }

  void _onOnboardingCompleted(
    AppOnboardingCompleted event,
    Emitter<AppState> emit,
  ) async {
    // 2. SAVE COMPLETION TO STORAGE
    await _userRepository.completeOnboarding();

    // 3. NAVIGATE TO HOME
    return state.user.isAnonymous
        ? emit(AppState.unauthenticated(user: state.user))
        : emit(AppState.authenticated(state.user));
  }
  Future<void> _onAppOpened(
    AppOpened event,
    Emitter<AppState> emit,
  ) async {
    final appOpenedCount = await _userRepository.fetchAppOpenedCount();

    final shouldShowSubscriptionOverlay =
        appOpenedCount == _appOpenedCountForSubscriptionOverlay - 1 &&
        !state.isUserSubscribed;

    final shouldRequestReview =
        appOpenedCount == _appOpenedCountForReview &&
        !state.isUserSubscribed;

    final shouldCheckBackupReminder =
        appOpenedCount > 0 &&
        appOpenedCount % _appOpenedCountForBackupReminder == 0;

    if (shouldShowSubscriptionOverlay) {
      emit(
        state.copyWith(
          showSubscriptionOverlay: true,
          showBackupReminder: false,
        ),
      );
    } else if (shouldRequestReview) {
      await _userRepository.requestAppReview();
    } else if (shouldCheckBackupReminder) {
      final daysSinceBackup =
          await _dataBackupRepository.getDaysSinceLastBackup();

      if (daysSinceBackup > 7) {
        emit(
          state.copyWith(
            showSubscriptionOverlay: false,
            showBackupReminder: true,
          ),
        );
      }
    }

    await _userRepository.incrementAppOpenedCount();
  }


  Future<void> _onAppResumed(AppResumed event, Emitter<AppState> emit) async {
    // User opened the app -> Cancel the "We miss you" notification via Repo
    await _notificationsRepository.cancelRetention();
    add(const AppConfigLoaded());
  }

  Future<void> _onAppBackgrounded(
    AppBackgrounded event,
    Emitter<AppState> emit,
  ) async {
    // User left the app -> Schedule the notification via Repo
    await _notificationsRepository.scheduleRetentionIfEnabled();
  }

  void _onBackupReminderDismissed(
    AppBackupReminderDismissed event,
    Emitter<AppState> emit,
  ) {
    emit(state.copyWith(showBackupReminder: false));
  }

  Future<void> _onAppConfigLoaded(
    AppConfigLoaded event,
    Emitter<AppState> emit,
  ) async {
    try {
      await _remoteConfigRepository.initializeConfig();

      // 1. Check Maintenance Mode
      if (_remoteConfigRepository.isMaintenanceMode) {
        return emit(state.copyWith(status: AppStatus.maintenance));
      }

      // 2. Check Force Update
      final minVersionStr = _remoteConfigRepository.minimumAppVersion;
      if (minVersionStr != null) {
        final currentVersion = _packageInfoClient.packageVersion;
        if (_isUpdateRequired(currentVersion, minVersionStr)) {
          return emit(state.copyWith(status: AppStatus.updateRequired));
        }
      }

      // 3. RECOVERY LOGIC (NEW!)
      // If we made it here, there is NO maintenance and NO update required.
      // If the user was previously stuck on the maintenance/update screen, let them back in!
      if (state.status == AppStatus.maintenance ||
          state.status == AppStatus.updateRequired) {
        if (state.user.isAnonymous) {
          emit(AppState.unauthenticated(user: state.user));
        } else {
          emit(AppState.authenticated(state.user));
        }
      }
    } catch (_) {
      // If config fails completely and cache is empty, just let the app run normally.
    }
  }

  // Simple semver comparison helper (e.g., '1.0.2' vs '1.1.0')
  bool _isUpdateRequired(String current, String requiredVersion) {
    try {
      // 1. Strip out build numbers (e.g., "0.1.0+1" becomes "0.1.0")
      final cleanCurrent = current.split('+').first;
      final cleanRequired = requiredVersion.split('+').first;

      final currParts = cleanCurrent.split('.').map(int.parse).toList();
      final reqParts = cleanRequired.split('.').map(int.parse).toList();

      for (int i = 0; i < 3; i++) {
        // Default to 0 if the version string is too short (e.g., "1.0" instead of "1.0.0")
        final c = i < currParts.length ? currParts[i] : 0;
        final r = i < reqParts.length ? reqParts[i] : 0;

        if (c < r) return true; // Current is older than required -> Update!
        if (c > r) return false; // Current is newer than required -> No update.
      }
      return false; // They are exactly the same
    } catch (_) {
      // If version parsing fails for any reason, default to false so we don't accidentally lock the user out.
      return false;
    }
  }

  void _onAppDeepLinkReceived(
    AppDeepLinkReceived event,
    Emitter<AppState> emit,
  ) {
    emit(state.copyWith(deepLinkUri: event.uri));
  }

  void _onAppDeepLinkHandled(AppDeepLinkHandled event, Emitter<AppState> emit) {
    // Pass clearDeepLink: true to nullify it after navigation
    emit(state.copyWith(clearDeepLink: true));
  }

  void _onAppNetworkStateChanged(
    AppNetworkStateChanged event,
    Emitter<AppState> emit,
  ) {
    emit(state.copyWith(isOffline: event.isOffline));
  }

  @override
  Future<void> close() {
    _deepLinkSubscription.cancel();
    _userSubscription.cancel();
    _configRefreshTimer?.cancel();
    _networkSubscription.cancel();
    return super.close();
  }
}
