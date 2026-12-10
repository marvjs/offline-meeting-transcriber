import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

abstract class NotificationsClient {
  /// Initializes the local notification engine natively
  Future<void> initialize();

  /// Schedules a notification to fire in the future
  Future<void> scheduleRetentionNotification({required Duration delay});

  /// Cancels any pending local notifications
  Future<void> cancelAllNotifications();
}

/// The Zero-Cost Edge Implementation
class LocalNotificationsClient implements NotificationsClient {
  LocalNotificationsClient({required this.retentionTitle, required this.retentionBody, required this.retentionChannel});
  final String Function() retentionTitle;
  final String Function() retentionBody;
  final String Function() retentionChannel;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();

    // Setup Android & iOS native initialization settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
  }

  @override
  Future<void> scheduleRetentionNotification({required Duration delay}) async {
    if (kIsWeb) return;

    await cancelAllNotifications(); // Clear old ones first

    final scheduledDate = tz.TZDateTime.now(tz.local).add(delay);

    await _plugin.zonedSchedule(
      0, // Notification ID
      retentionTitle(),
      retentionBody(),
      scheduledDate,
      NotificationDetails(android: AndroidNotificationDetails('retention_channel', retentionChannel()), iOS: const DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;  
    await _plugin.cancelAll();
  }
}
