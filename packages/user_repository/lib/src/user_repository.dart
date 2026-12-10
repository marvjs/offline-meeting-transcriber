import 'dart:async';
import 'package:app_review_client/app_review_client.dart';
import 'package:flutter/foundation.dart';

import 'package:authentication_client/authentication_client.dart';
import 'package:email_launcher/email_launcher.dart';
import 'package:equatable/equatable.dart';
import 'package:package_info_client/package_info_client.dart';
import 'package:purchase_client/purchase_client.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:storage/storage.dart';
import 'package:user_repository/user_repository.dart';

part 'user_storage.dart';

/// {@template user_failure}
/// A base failure for the user repository failures.
/// {@endtemplate}
abstract class UserFailure with EquatableMixin implements Exception {
  /// {@macro user_failure}
  const UserFailure(this.error);

  /// The error which was caught.
  final Object error;

  @override
  List<Object> get props => [error];
}

/// {@template fetch_app_opened_count_failure}
/// Thrown when fetching app opened count fails.
/// {@endtemplate}
class FetchAppOpenedCountFailure extends UserFailure {
  /// {@macro fetch_app_opened_count_failure}
  const FetchAppOpenedCountFailure(super.error);
}

/// {@template increment_app_opened_count_failure}
/// Thrown when incrementing app opened count fails.
/// {@endtemplate}
class IncrementAppOpenedCountFailure extends UserFailure {
  /// {@macro increment_app_opened_count_failure}
  const IncrementAppOpenedCountFailure(super.error);
}

/// {@template fetch_current_subscription_failure}
/// An exception thrown when fetching current subscription fails.
/// {@endtemplate}
class FetchCurrentSubscriptionFailure extends UserFailure {
  /// {@macro fetch_current_subscription_failure}
  const FetchCurrentSubscriptionFailure(super.error);
}

/// {@template open_support_email_failure}
/// An exception thrown when opening support email fails.
/// {@endtemplate}
class RequestAppReviewFailure extends UserFailure {
  /// {@macro request_app_review_failure}
  const RequestAppReviewFailure(super.error);
}

class HasCompletedOnboardingFailure extends UserFailure {
  const HasCompletedOnboardingFailure(super.error);
}

class CompleteOnboardingFailure extends UserFailure {
  const CompleteOnboardingFailure(super.error);
}

/// {@template user_repository}
/// Repository which manages the user domain.
/// {@endtemplate}
class UserRepository {
  /// {@macro user_repository}
  UserRepository({
    required AuthenticationClient authenticationClient,
    required UserStorage storage,
    required PurchaseClient purchaseClient,
    required PackageInfoClient packageInfoClient,
    required EmailLauncher emailLauncher,
    required AppReviewClient appReviewClient,
  }) : _authenticationClient = authenticationClient,
       _purchaseClient = purchaseClient,
       _storage = storage,
       _packageInfoClient = packageInfoClient,
       _emailLauncher = emailLauncher,
       _appReviewClient = appReviewClient;

  final AuthenticationClient _authenticationClient;
  final UserStorage _storage;
  final PurchaseClient _purchaseClient;
  final PackageInfoClient _packageInfoClient;
  final EmailLauncher _emailLauncher;
  final AppReviewClient _appReviewClient;

  /// Stream of [User] which will emit the current user when
  /// the authentication state or the subscription plan changes.
  ///
  Stream<User> get user =>
      Rx.combineLatest2<AuthenticationUser, SubscriptionPlan, User>(
        _authenticationClient.user,
        _currentSubscriptionPlanSubject.stream,
        (authenticationUser, subscriptionPlan) => User.fromAuthenticationUser(
          authenticationUser: authenticationUser,
          subscriptionPlan: subscriptionPlan,
        ),
      ).asBroadcastStream();

  final BehaviorSubject<SubscriptionPlan> _currentSubscriptionPlanSubject =
      BehaviorSubject.seeded(SubscriptionPlan.none);

  /// Returns the number of times the app was opened.
  Future<int> fetchAppOpenedCount() async {
    try {
      return await _storage.fetchAppOpenedCount();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(FetchAppOpenedCountFailure(error), stackTrace);
    }
  }

  /// Increments the number of times the app was opened by 1.
  Future<void> incrementAppOpenedCount() async {
    try {
      final value = await fetchAppOpenedCount();
      final result = value + 1;
      await _storage.setAppOpenedCount(count: result);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        IncrementAppOpenedCountFailure(error),
        stackTrace,
      );
    }
  }

  /// Updates the current subscription plan of the user.
  Future<void> updateSubscriptionPlan() async {
    try {
      // 1. Fetch pure DTOs from the client instead of CustomerInfo
      final activeEntitlements = await _purchaseClient.getActiveEntitlements();
      SubscriptionPlan activePlan = SubscriptionPlan.none;

      if (activeEntitlements.isNotEmpty) {
        final activeEntitlement = activeEntitlements.first;

        // 2. Try to parse using the clean Entitlement Identifier (Best Practice)
        activePlan = SubscriptionPlanX.parse(activeEntitlement.entitlementId);

        // 3. Fallback to parsing the raw Product ID if Entitlement mapping fails
        if (activePlan == SubscriptionPlan.none) {
          activePlan = SubscriptionPlanX.parse(activeEntitlement.productId);
        }
      }

      _currentSubscriptionPlanSubject.add(activePlan);
    } on PurchaseClientException catch (error, stackTrace) {
      // Catch our custom client exception if RevenueCat fails natively
      Error.throwWithStackTrace(
        FetchCurrentSubscriptionFailure(error.message),
        stackTrace,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        FetchCurrentSubscriptionFailure(error),
        stackTrace,
      );
    }
  }

  /// Constructs a support email pre-filled with device and app data
  Future<void> openSupportEmail() async {
    final platform = kIsWeb ? 'Web' : defaultTargetPlatform.name;
    final appVersion = _packageInfoClient.packageVersion;

    final body =
        '''

Please describe your issue above this line.

-----------------------------
Diagnostic Info (Please leave intact):
App Version: $appVersion
Platform: $platform
-----------------------------
''';

    await _emailLauncher.composeEmail(
      to: 'support@yourdomain.com', // TODO: Add your real support email
      subject: 'Support Request: ${_packageInfoClient.appName}',
      body: body,
    );
  }

  /// Requests a native app review if the device supports it.
  Future<void> requestAppReview() async {
    try {
      if (await _appReviewClient.isAvailable()) {
        await _appReviewClient.requestReview();
      }
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(RequestAppReviewFailure(error), stackTrace);
    }
  }

  /// Checks if the user has completed the onboarding flow.
  Future<bool> hasCompletedOnboarding() async {
    try {
      return await _storage.hasCompletedOnboarding();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        HasCompletedOnboardingFailure(error),
        stackTrace,
      );
    }
  }

  /// Marks the onboarding flow as completed.
  Future<void> completeOnboarding() async {
    try {
      await _storage.completeOnboarding();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(CompleteOnboardingFailure(error), stackTrace);
    }
  }
}
