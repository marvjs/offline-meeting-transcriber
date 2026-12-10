import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'exceptions.dart';
import 'models.dart';

typedef ApiKeyProvider = Future<String?> Function();

class FcmHubClient {
  FcmHubClient({
    required String baseUrl,
    required String tenantSlug,
    required ApiKeyProvider apiKeyProvider,
    http.Client? httpClient,
  }) : this._(
          baseUrl: baseUrl,
          tenantSlug: tenantSlug,
          httpClient: httpClient,
          apiKeyProvider: apiKeyProvider,
        );

  FcmHubClient.localhost({
    required String tenantSlug,
    required ApiKeyProvider apiKeyProvider,
    http.Client? httpClient,
  }) : this._(
          baseUrl: 'http://10.0.2.2:8000',
          tenantSlug: tenantSlug,
          httpClient: httpClient,
          apiKeyProvider: apiKeyProvider,
        );

  FcmHubClient._({
    required String baseUrl,
    required String tenantSlug,
    required ApiKeyProvider apiKeyProvider,
    http.Client? httpClient,
  })  : _baseUrl = baseUrl,
        _tenantSlug = tenantSlug,
        _httpClient = httpClient ?? http.Client(),
        _apiKeyProvider = apiKeyProvider;

  final String _baseUrl;
  final String _tenantSlug;
  final http.Client _httpClient;
  final ApiKeyProvider _apiKeyProvider;

  Future<NotificationResponse> _postPayload(Map<String, dynamic> payload) async {
    final uri = Uri.parse('$_baseUrl/api/$_tenantSlug/notify-followers/');
    final apiKey = await _apiKeyProvider();
    
    final response = await _httpClient.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'X-API-Key': apiKey ?? '',
      },
      body: jsonEncode(payload),
    );

    Map<String, dynamic> responseBody;
    try {
      responseBody = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (error) {
      throw FcmHubMalformedResponse(error: error);
    }

    if (response.statusCode != HttpStatus.ok) {
      throw FcmHubRequestFailure(
        body: responseBody,
        statusCode: response.statusCode,
      );
    }
    return NotificationResponse.fromJson(responseBody);
  }

  /// 1. TOPIC NOTIFICATION (Categories, General News)
  /// Triggers a notification to all users subscribed to an FCM Topic.
  Future<NotificationResponse> notifyTopic({
    required String topicName,
    required String title,
    required String body,
  }) async {
    return _postPayload({
      "target_type": "topic",
      "topic_name": topicName,
      "title": title,
      "body": body,
    });
  }

  /// 2. RELATIONAL NOTIFICATION (Social Media Scale)
  /// Gets user IDs from a relationship collection, reads their central tokens, and sends.
  Future<NotificationResponse> notifyRelational({
    required String relationshipPath,
    required String title,
    required String body,
    String usersCollection = 'users',
    String userIdField = '__name__', // Defaults to the document ID in the followers collection
    String userTokenField = 'fcm_token',
  }) async {
    return _postPayload({
      "target_type": "relational",
      "relationship_path": relationshipPath,
      "users_collection": usersCollection,
      "user_id_field": userIdField,
      "user_token_field": userTokenField,
      "title": title,
      "body": body,
    });
  }

  /// 3. DIRECT NOTIFICATION (Simple Small-Scale Apps)
  /// Reads tokens directly from the provided collection.
  Future<NotificationResponse> notifyDirect({
    required String collectionPath,
    required String title,
    required String body,
    String tokenField = 'fcm_token',
  }) async {
    return _postPayload({
      "target_type": "direct",
      "collection_path": collectionPath,
      "token_field": tokenField,
      "title": title,
      "body": body,
    });
  }
}