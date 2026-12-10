/// {@template remote_config_malformed_response}
/// An exception thrown when there is a problem decoding the response body.
/// {@endtemplate}
class RemoteConfigMalformedResponse implements Exception {
  const RemoteConfigMalformedResponse({required this.error});
  final Object error;
}

/// {@template remote_config_request_failure}
/// An exception thrown when an http request failure occurs.
/// {@endtemplate}
class RemoteConfigRequestFailure implements Exception {
  const RemoteConfigRequestFailure({
    required this.statusCode,
    required this.body,
  });
  final int statusCode;
  final String body;
}