import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:offline_meeting_transcriber/meeting/strings.dart';
import 'package:ads_consent_client/ads_consent_client.dart';
import 'package:app_review_client/app_review_client.dart';
import 'package:authentication_client/authentication_client.dart';
import 'package:data_backup_repository/data_backup_repository.dart';
import 'package:deep_link_client/deep_link_client.dart';
import 'package:deep_link_repository/deep_link_repository.dart';
import 'package:email_launcher/email_launcher.dart';
import 'package:aes_encryption_client/aes_encryption_client.dart';
import 'package:file_picker_client/file_picker_client.dart';
import 'package:ml_client/ml_client.dart';
import 'package:network_client/network_client.dart';
import 'package:network_repository/network_repository.dart';
import 'package:notifications_client/notifications_client.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:remote_config_client/remote_config_client.dart';
import 'package:remote_config_repository/remote_config_repository.dart';
import 'package:share_launcher/share_launcher.dart';
import 'package:todo_repository/todo_repository.dart';
import 'package:offline_meeting_transcriber/app/app.dart';
import 'package:offline_meeting_transcriber/main/main.dart';
import 'package:offline_meeting_transcriber/src/version.dart';
import 'package:package_info_client/package_info_client.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:permission_client/permission_client.dart';
import 'package:persistent_storage/persistent_storage.dart';
import 'package:user_repository/user_repository.dart';
import 'package:purchase_client/purchase_client.dart';

SemanticsHandle? _apfSemantics;

void main() => runMeetingApp();

void runMeetingApp({bool captureWeb = false}) {
  bootstrap((sharedPreferences, localDatabaseClient) async {
    if (kIsWeb && captureWeb) {
      _apfSemantics ??= SemanticsBinding.instance.ensureSemantics();
    }

    final savedLocale = sharedPreferences.getString('meeting_locale');
    if (savedLocale != null && languageNames.containsKey(savedLocale))
      meetingLocale.value = Locale(savedLocale);
    final persistentStorage = PersistentStorage(
      sharedPreferences: sharedPreferences,
    );

    final shareLauncher = ShareLauncher();

    const revenueCatAndroidApiKey = String.fromEnvironment(
      'REVENUECAT_ANDROID_API_KEY',
    );

    const revenueCatIosApiKey = String.fromEnvironment(
      'REVENUECAT_IOS_API_KEY',
    );

    const useFakePurchaseClient = bool.fromEnvironment(
      'USE_FAKE_PURCHASE_CLIENT',
      defaultValue: false,
    );

    final PurchaseClient purchaseClient =
        (useFakePurchaseClient || (kIsWeb && captureWeb))
        ? FakePurchaseClient()
        : PurchaseClient(
            androidApiKey: revenueCatAndroidApiKey,
            iosApiKey: revenueCatIosApiKey,
          );

    await purchaseClient.initialize();

    const permissionClient = PermissionClient();

    // TODO: Replace with actual app name and package name when ready
    final packageInfoClient = PackageInfoClient(
      appName: 'Meeting Notes',
      packageName: 'com.marvsys.offline_meeting_transcriber',
      packageVersion: packageVersion,
    );

    final authenticationClient = ZeroInfraAuthClient();

    final appReviewClient = AppReviewClient();

    final adsConsentClient = AdsConsentClient();

    final filePickerClient =
        DefaultFilePickerClient(); // You can replace this with a custom implementation if need

    final encryptionClient = AesEncryptionClient();

    // TODO: Replace with your actual remote config URL when ready
    final remoteConfigClient = RemoteConfigClient(
      configUrl: 'TODO: Add your remote config URL here',
    );
    final fakeRemoteConfigClient = FakeRemoteConfigClient();

    final deepLinkClient = AppDeepLinkClient();

    final networkClient = ConnectivityNetworkClient();
    // final mlClient = GoogleMlClient();

    final userRepository = UserRepository(
      storage: UserStorage(storage: persistentStorage),
      purchaseClient: purchaseClient,
      authenticationClient: authenticationClient,
      packageInfoClient: packageInfoClient,
      emailLauncher: EmailLauncher(),
      appReviewClient: appReviewClient,
    );
    try {
      await userRepository.updateSubscriptionPlan();
    } catch (_) {
      /* Core local workspace must still open. */
    }

    final purchaseRepository = PurchaseRepository(
      purchaseClient: purchaseClient,
    );

    final notificationsRepository = NotificationsRepository(
      permissionClient: permissionClient,
      storage: NotificationsStorage(storage: persistentStorage),
      notificationsClient: LocalNotificationsClient(
        retentionTitle: () =>
            meetingCurrentLocalization().meetingNotificationTitle,
        retentionBody: () =>
            meetingCurrentLocalization().meetingNotificationBody,
        retentionChannel: () =>
            meetingCurrentLocalization().meetingNotificationChannel,
      ),
    );

    // TODO: Add any future collections to collectionsToBackup!
    final dataBackupRepository = DataBackupRepository(
      localDatabaseClient: localDatabaseClient,
      shareLauncher: shareLauncher,
      collectionsToBackup: const {'todos'},
      filePickerClient: filePickerClient,
      storage: DataBackupStorage(storage: persistentStorage),
      encryptionClient: encryptionClient,
    );

    final remoteConfigRepository = RemoteConfigRepository(
      remoteConfigClient: fakeRemoteConfigClient,
      storage: persistentStorage,
    );

    final deepLinkRepository = DeepLinkRepository(
      deepLinkClient: deepLinkClient,
    );

    final networkRepository = NetworkRepository(networkClient: networkClient);

    final mlClient = GoogleMlClient();
    final todoRepository = TodoRepository(
      localDatabaseClient: localDatabaseClient,
    );
    return App(
      userRepository: userRepository,
      purchaseRepository: purchaseRepository,
      adsConsentClient: adsConsentClient,
      notificationsRepository: notificationsRepository,
      dataBackupRepository: dataBackupRepository,
      remoteConfigRepository: remoteConfigRepository,
      packageInfoClient: packageInfoClient,
      deepLinkRepository: deepLinkRepository,
      networkRepository: networkRepository,
      mlClient: mlClient,
      hasCompletedOnboarding: true,
      user: await userRepository.user.first,
      todoRepository: todoRepository,
    );
  });
}
