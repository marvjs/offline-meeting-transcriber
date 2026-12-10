part of 'user_repository.dart';

/// Storage keys for the [UserStorage].
abstract class UserStorageKeys {
  /// Number of times that a user opened the application.
  static const appOpenedCount = '__app_opened_count_key__';
  static const onboardingCompleted = '__has_completed_onboarding__';
}

/// {@template user_storage}
/// Storage for the [UserRepository].
/// {@endtemplate}
class UserStorage {
  /// {@macro user_storage}
  const UserStorage({required Storage storage}) : _storage = storage;

  final Storage _storage;

  /// Sets the number of times the app was opened.
  Future<void> setAppOpenedCount({required int count}) => _storage.write(
    key: UserStorageKeys.appOpenedCount,
    value: count.toString(),
  );

  /// Fetches the number of times the app was opened value from Storage.
  Future<int> fetchAppOpenedCount() async {
    final count = await _storage.read(key: UserStorageKeys.appOpenedCount);
    return int.parse(count ?? '0');
  }

  /// Checks if the user has completed the onboarding flow.
  Future<bool> hasCompletedOnboarding() async {
    final value = await _storage.read(key: UserStorageKeys.onboardingCompleted);
    return value == 'true';
  }

  /// Marks the onboarding flow as completed.
  Future<void> completeOnboarding() async {
    await _storage.write(
      key: UserStorageKeys.onboardingCompleted,
      value: 'true',
    );
  }
}
