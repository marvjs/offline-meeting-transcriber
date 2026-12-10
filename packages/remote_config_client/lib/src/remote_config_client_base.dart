import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:remote_config_client/remote_config_client.dart';

/// {@template remote_config_client}
/// A Dart API client to fetch the remote config JSON from a raw URL.
/// {@endtemplate}
class RemoteConfigClient {
  /// {@macro remote_config_client}
  RemoteConfigClient({
    required String configUrl,
    http.Client? httpClient,
  })  : _configUrl = configUrl,
        _httpClient = httpClient ?? http.Client();

  final String _configUrl;
  final http.Client _httpClient;

  /// Fetches the JSON configuration from the remote URL.
  Future<Map<String, dynamic>> fetchConfig() async {
    final uri = Uri.parse(_configUrl);
    
    // In a zero-cost architecture, GitHub Raw URLs cache aggressively.
    // To ensure edge delivery, we append a timestamp cache-buster if needed, 
    // but GitHub's default Fastly CDN (5 min cache) is usually perfect.
    final response = await _httpClient.get(uri);

    if (response.statusCode != HttpStatus.ok) {
      throw RemoteConfigRequestFailure(
        statusCode: response.statusCode,
        body: response.body,
      );
    }

    try {
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (error) {
      throw RemoteConfigMalformedResponse(error: error);
    }
  }
}


// return {
//   "maintenance_mode": true,
//   // or
//   // "maintenance_mode": false,
//   // "minimum_app_version": "9.9.9",
//   // "update_url": "https://flutter.dev"
// };
 
 
 
class FakeRemoteConfigClient extends RemoteConfigClient {
  FakeRemoteConfigClient()
      : super(configUrl: 'https://fake-config.test');

  @override
  Future<Map<String, dynamic>> fetchConfig() async {
    return {
      'maintenance_mode': false,
      'minimum_app_version': '0.1.0',
      'update_url': 'https://flutter.dev',
    };
  }
}