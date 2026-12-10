import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:notifications_client/notifications_client.dart';
import 'package:permission_client/permission_client.dart';
import 'package:storage/storage.dart';

part 'notifications_storage.dart';

abstract class NotificationsFailure with EquatableMixin implements Exception {
  const NotificationsFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class ToggleNotificationsFailure extends NotificationsFailure {
  const ToggleNotificationsFailure(super.error);
}

class FetchNotificationsEnabledFailure extends NotificationsFailure {
  const FetchNotificationsEnabledFailure(super.error);
}

/// {@template notifications_repository}
/// A generic repository that manages notification permissions and topic subscriptions.
/// {@endtemplate}
class NotificationsRepository {
  /// {@macro notifications_repository}
  NotificationsRepository({
    required PermissionClient permissionClient,
    required NotificationsStorage storage,
    required NotificationsClient notificationsClient,
  }) : _permissionClient = permissionClient,
       _storage = storage,
       _notificationsClient = notificationsClient {
    _notificationsClient.initialize();
  }

  final PermissionClient _permissionClient;
  final NotificationsStorage _storage;
  final NotificationsClient _notificationsClient;

  Future<void> toggleNotifications({required bool enable}) async {
    try {
      if (enable) {
        final permissionStatus = await _permissionClient.notificationsStatus();

        if (permissionStatus.isPermanentlyDenied ||
            permissionStatus.isRestricted) {
          await _permissionClient.openPermissionSettings();
          return;
        }

        if (permissionStatus.isDenied) {
          final updatedPermissionStatus = await _permissionClient
              .requestNotifications();
          if (!updatedPermissionStatus.isGranted) {
            return;
          }
        }
      }

      await _storage.setNotificationsEnabled(enabled: enable);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(ToggleNotificationsFailure(error), stackTrace);
    }
  }

  Future<bool> fetchNotificationsEnabled() async {
    try {
      final results = await Future.wait([
        _permissionClient.notificationsStatus(),
        _storage.fetchNotificationsEnabled(),
      ]);

      final permissionStatus = results.first as PermissionStatus;
      final notificationsEnabled = results.last as bool;

      return permissionStatus.isGranted && notificationsEnabled;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        FetchNotificationsEnabledFailure(error),
        stackTrace,
      );
    }
  }

  /// Applies the retention schedule if notifications are allowed
  Future<void> scheduleRetentionIfEnabled() async {
    final isEnabled = await fetchNotificationsEnabled();
    if (isEnabled) {
      // Schedule for 3 days from now
      await _notificationsClient.scheduleRetentionNotification(
        delay: const Duration(days: 3),
      );
    }
  }

  /// Cancels the retention schedule (called when user opens the app)
  Future<void> cancelRetention() async {
    await _notificationsClient.cancelAllNotifications();
  }
}
