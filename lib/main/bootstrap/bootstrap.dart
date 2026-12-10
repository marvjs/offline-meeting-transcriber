import 'dart:async';

import 'package:sqlite_local_database_client/sqlite_local_database_client.dart';
import 'package:offline_meeting_transcriber/main/bootstrap/app_bloc_observer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_database_client/local_database_client.dart';

typedef AppBuilder =
    Future<Widget> Function(
      // TODO: Add app dynamic links
      SharedPreferences sharedPreferences,
      LocalDatabaseClient localDatabaseClient,
    );

Future<void> bootstrap(AppBuilder builder) async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      final blocObserver = AppBlocObserver();
      Bloc.observer = blocObserver;

      final String storagePath = kIsWeb
          ? '' // Web doesn't use a physical path
          : (await getApplicationSupportDirectory()).path;

      HydratedBloc.storage = await HydratedStorage.build(
        storageDirectory: kIsWeb ? HydratedStorageDirectory.web : HydratedStorageDirectory(storagePath),
      );



      final LocalDatabaseClient localDatabaseClient = kIsWeb
          ? FakeLocalDatabaseClient()
          : SqliteLocalDatabaseClient();

      try {
        await localDatabaseClient.initialize();
      } catch (e) {
        if (kDebugMode) {
          print('Database Initialization Failed: $e');
        }
      }
      final sharedPreferences = await SharedPreferences.getInstance();

      if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
        unawaited(MobileAds.instance.initialize());
      }

      runApp(await builder(sharedPreferences, localDatabaseClient));
    },
    (error, stackTrace) {
      if (kDebugMode) {
        print('🚨 FATAL BOOTSTRAP ERROR: $error');
        print(stackTrace);
      }
    },
  );
}
