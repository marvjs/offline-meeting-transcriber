import 'package:in_app_review/in_app_review.dart';

/// {@template app_review_client}
/// A client that wraps the native in-app review APIs.
/// {@endtemplate}
class AppReviewClient {
  /// {@macro app_review_client}
  AppReviewClient();

  final InAppReview _inAppReview = InAppReview.instance;

  /// Checks if the native review UI is available on this device.
  Future<bool> isAvailable() => _inAppReview.isAvailable();

  /// Requests the native review prompt to show.
  Future<void> requestReview() => _inAppReview.requestReview();
}
