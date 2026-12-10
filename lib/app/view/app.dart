import 'package:ads_consent_client/ads_consent_client.dart';
import 'package:offline_meeting_transcriber/meeting/strings.dart';
import 'package:data_backup_repository/data_backup_repository.dart';
import 'package:deep_link_repository/deep_link_repository.dart';
import 'package:ml_client/ml_client.dart';
import 'package:network_repository/network_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:package_info_client/package_info_client.dart';
import 'package:remote_config_repository/remote_config_repository.dart';
import 'package:todo_repository/todo_repository.dart';
import 'package:offline_meeting_transcriber/app/app.dart';
import 'package:offline_meeting_transcriber/app/routes/routes.dart';

import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/theme_selector/bloc/theme_mode_bloc.dart';
import 'package:flow_builder/flow_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:purchase_repository/purchase_repository.dart';

import 'package:user_repository/user_repository.dart';

class App extends StatelessWidget {
  const App({
    required UserRepository userRepository,
    required PurchaseRepository purchaseRepository,
    required AdsConsentClient adsConsentClient,
    required NotificationsRepository notificationsRepository,
    required TodoRepository todoRepository,
    required DataBackupRepository dataBackupRepository,
    required RemoteConfigRepository remoteConfigRepository,
    required PackageInfoClient packageInfoClient,
    required DeepLinkRepository deepLinkRepository,
    required NetworkRepository networkRepository,
    required MachineLearningClient mlClient,
    required bool hasCompletedOnboarding,
    required User user,
    super.key,
  }) : _userRepository = userRepository,
       _purchaseRepository = purchaseRepository,
       _adsConsentClient = adsConsentClient,
       _notificationsRepository = notificationsRepository,
       _todoRepository = todoRepository,
       _dataBackupRepository = dataBackupRepository,
       _remoteConfigRepository = remoteConfigRepository,
       _packageInfoClient = packageInfoClient,
       _deepLinkRepository = deepLinkRepository,
       _networkRepository = networkRepository,
       _mlClient = mlClient,
       _hasCompletedOnboarding = hasCompletedOnboarding,
       _user = user;

  final UserRepository _userRepository;
  final PurchaseRepository _purchaseRepository;
  final AdsConsentClient _adsConsentClient;
  final NotificationsRepository _notificationsRepository;
  final TodoRepository _todoRepository;
  final DataBackupRepository _dataBackupRepository;
  final RemoteConfigRepository _remoteConfigRepository;
  final PackageInfoClient _packageInfoClient;
  final DeepLinkRepository _deepLinkRepository;
  final NetworkRepository _networkRepository;
  final MachineLearningClient _mlClient;
  final bool _hasCompletedOnboarding;
  final User _user;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _userRepository),
        RepositoryProvider.value(value: _purchaseRepository),
        RepositoryProvider.value(value: _adsConsentClient),
        RepositoryProvider.value(value: _notificationsRepository),
        RepositoryProvider.value(value: _todoRepository),
        RepositoryProvider.value(value: _dataBackupRepository),
        RepositoryProvider.value(value: _remoteConfigRepository),
        RepositoryProvider.value(value: _packageInfoClient),
        RepositoryProvider.value(value: _deepLinkRepository),
        RepositoryProvider.value(value: _networkRepository),
        RepositoryProvider.value(value: _mlClient),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AppBloc(
              userRepository: _userRepository,
              notificationsRepository: _notificationsRepository,
              dataBackupRepository: _dataBackupRepository,
              remoteConfigRepository: _remoteConfigRepository,
              packageInfoClient: _packageInfoClient,
              deepLinkRepository: _deepLinkRepository,
              networkRepository: _networkRepository,
              hasCompletedOnboarding: _hasCompletedOnboarding,
              user: _user,
            )..add(const AppOpened()),
          ),
          BlocProvider(create: (_) => ThemeModeBloc()),

        ],
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // User opened the app! Cancel the "We miss you" notification immediately.
    context.read<AppBloc>().add(const AppResumed());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      context.read<AppBloc>().add(const AppBackgrounded());
    } else if (state == AppLifecycleState.resumed) {
      context.read<AppBloc>().add(const AppResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeModeBloc>().state;
    ThemeData design(Brightness brightness) {
      final colors = ColorScheme.fromSeed(seedColor: const Color(0xff6553b9), brightness: brightness);
      return ThemeData(useMaterial3: true, colorScheme: colors, scaffoldBackgroundColor: colors.surface,
        cardTheme: CardThemeData(elevation: 0, color: colors.surfaceContainerLow, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: colors.outlineVariant))),
        inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), filled: true, fillColor: colors.surfaceContainerLow),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48,48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
        textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(48,48))),
        appBarTheme: AppBarTheme(backgroundColor: colors.surface, surfaceTintColor: Colors.transparent),
      );
    }
    return ValueListenableBuilder<Locale?>(valueListenable: meetingLocale, builder: (context, locale, _) => MaterialApp(
      onGenerateTitle: (context) => tr(context, 'app'), locale: locale, debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: design(Brightness.light),
      darkTheme: design(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: meetingLocales,
      home: DeepLinkListener(
        child: FlowBuilder<AppStatus>(
          state: context.select((AppBloc bloc) => bloc.state.status),
          onGeneratePages: onGenerateAppViewPages,
        ),
      ),
    ));
  }
}
