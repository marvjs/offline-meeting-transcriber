/// {@template notification_response}
/// Represents a successful response from the FCM-HUB API.
/// {@endtemplate}
class NotificationResponse {
  /// {@macro notification_response}
  const NotificationResponse({
    required this.message,
    required this.totalTargets,
  });

  /// Factory to parse JSON into the model
  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      message: json['message'] as String? ?? '',
      totalTargets: json['total_targets'] as int? ?? 0,
    );
  }

  /// The success message from the hub.
  final String message;

  /// The number of targets the notification was sent to.
  final int totalTargets;
}