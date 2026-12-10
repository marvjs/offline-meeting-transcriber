/// {@template fcm_hub_malformed_response}
/// An exception thrown when there is a problem decoding the response body.
/// {@endtemplate}
class FcmHubMalformedResponse implements Exception {
  /// {@macro fcm_hub_malformed_response}
  const FcmHubMalformedResponse({required this.error});

  /// The associated error.
  final Object error;
}

/// {@template fcm_hub_request_failure}
/// An exception thrown when an http request failure occurs.
/// {@endtemplate}
class FcmHubRequestFailure implements Exception {
  /// {@macro fcm_hub_request_failure}
  const FcmHubRequestFailure({
    required this.statusCode,
    required this.body,
  });

  /// The associated http status code.
  final int statusCode;

  /// The associated response body.
  final Map<String, dynamic> body;
}