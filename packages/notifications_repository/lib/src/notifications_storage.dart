part of 'notifications_repository.dart';

abstract class NotificationsStorageKeys {
  static const notificationsEnabled = '__notifications_enabled_storage_key__';
  static const topicPreferences = '__topic_preferences_storage_key__';
}

/// {@template notifications_storage}
/// Storage for the [NotificationsRepository].
/// {@endtemplate}
class NotificationsStorage {
  /// {@macro notifications_storage}
  const NotificationsStorage({required Storage storage}) : _storage = storage;

  final Storage _storage;

  Future<void> setNotificationsEnabled({required bool enabled}) =>
      _storage.write(
        key: NotificationsStorageKeys.notificationsEnabled,
        value: enabled.toString(),
      );

  Future<bool> fetchNotificationsEnabled() async =>
      (await _storage.read(
        key: NotificationsStorageKeys.notificationsEnabled,
      ))?.parseBool() ??
      false;

  /// Sets the topic preferences to [topics] in Storage.
  Future<void> setTopicPreferences({required Set<String> topics}) async {
    // Storing strings is much easier: just JSON encode the string list
    final topicsEncoded = json.encode(topics.toList());
    await _storage.write(
      key: NotificationsStorageKeys.topicPreferences,
      value: topicsEncoded,
    );
  }

  /// Fetches the topic preferences value from Storage.
  Future<Set<String>?> fetchTopicPreferences() async {
    final topics = await _storage.read(
      key: NotificationsStorageKeys.topicPreferences,
    );
    if (topics == null) {
      return null;
    }

    return List<String>.from(json.decode(topics) as List<dynamic>).toSet();
  }
}

extension _BoolFromStringParsing on String {
  bool parseBool() {
    return toLowerCase() == 'true';
  }
}
