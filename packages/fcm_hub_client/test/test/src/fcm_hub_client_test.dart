// test/src/fcm_hub_client_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:fcm_hub_client/src/exceptions.dart'; // Adjust path if needed
import 'package:fcm_hub_client/src/fcm_hub_client.dart'; // Adjust path if needed
import 'package:fcm_hub_client/src/models.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

// Create a Mock class for the HTTP Client
class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockHttpClient;
  late FcmHubClient client;

  const baseUrl = 'https://api.example.com';
  const tenantSlug = 'test-tenant';
  const apiKey = 'test-api-key';

  setUpAll(() {
    // Mocktail requires fallback values for custom types like Uri when using any()
    registerFallbackValue(Uri.parse('http://localhost'));
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    client = FcmHubClient(
      baseUrl: baseUrl,
      tenantSlug: tenantSlug,
      apiKeyProvider: () async => apiKey,
      httpClient: mockHttpClient,
    );
  });

  group('FcmHubClient Initialization', () {
    test('localhost constructor sets correct base URL', () async {
      final localClient = FcmHubClient.localhost(
        tenantSlug: tenantSlug,
        apiKeyProvider: () async => apiKey,
        httpClient: mockHttpClient,
      );

      when(() => mockHttpClient.post(any(),
          headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response('{}', HttpStatus.ok));

      await localClient.notifyTopic(topicName: 'a', title: 'b', body: 'c');

      // Verify the URL constructed used the Android Emulator localhost IP
      final captured = verify(() => mockHttpClient.post(captureAny(),
          headers: any(named: 'headers'), body: any(named: 'body'))).captured;
      final uri = captured.first as Uri;
      
      expect(uri.toString(), 'http://10.0.2.2:8000/api/test-tenant/notify-followers/');
    });
  });

  group('FcmHubClient Broadcasting', () {
    final expectedUri = Uri.parse('$baseUrl/api/$tenantSlug/notify-followers/');
    final defaultHeaders = {
      'Content-Type': 'application/json',
      'X-API-Key': apiKey,
    };

    test('notifyTopic sends correct payload', () async {
      when(() => mockHttpClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async =>
              http.Response('{"message":"Topic OK", "total_targets":1}', 200));

      final response = await client.notifyTopic(
        topicName: 'news',
        title: 'Breaking News',
        body: 'Check this out',
      );

      expect(response, isA<NotificationResponse>());
      expect(response.totalTargets, 1);

      // Verify exactly what was sent to the server
      verify(() => mockHttpClient.post(
            expectedUri,
            headers: defaultHeaders,
            body: jsonEncode({
              "target_type": "topic",
              "topic_name": "news",
              "title": "Breaking News",
              "body": "Check this out"
            }),
          )).called(1);
    });

    test('notifyRelational sends correct payload and handles defaults', () async {
      when(() => mockHttpClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async =>
              http.Response('{"message":"Relational OK", "total_targets":50}', 200));

      await client.notifyRelational(
        relationshipPath: 'creators/123/followers',
        title: 'New Post',
        body: 'Like and subscribe',
      );

      verify(() => mockHttpClient.post(
            expectedUri,
            headers: defaultHeaders,
            body: jsonEncode({
              "target_type": "relational",
              "relationship_path": "creators/123/followers",
              "users_collection": "users", // Default
              "user_id_field": "__name__", // Default
              "user_token_field": "fcm_token", // Default
              "title": "New Post",
              "body": "Like and subscribe"
            }),
          )).called(1);
    });

    test('notifyDirect sends correct payload', () async {
      when(() => mockHttpClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async =>
              http.Response('{"message":"Direct OK", "total_targets":3}', 200));

      await client.notifyDirect(
        collectionPath: 'small_users_collection',
        title: 'Direct Hello',
        body: 'Direct World',
      );

      verify(() => mockHttpClient.post(
            expectedUri,
            headers: defaultHeaders,
            body: jsonEncode({
              "target_type": "direct",
              "collection_path": "small_users_collection",
              "token_field": "fcm_token",
              "title": "Direct Hello",
              "body": "Direct World"
            }),
          )).called(1);
    });
  });

  group('FcmHubClient Error Handling', () {
    test('throws FcmHubRequestFailure on non-200 status code', () async {
      when(() => mockHttpClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async =>
              http.Response('{"error":"Unauthorized: Invalid API Key"}', 401));

      expect(
        () => client.notifyTopic(topicName: 'a', title: 'b', body: 'c'),
        throwsA(isA<FcmHubRequestFailure>()),
      );
    });

    test('throws FcmHubMalformedResponse on invalid JSON', () async {
      when(() => mockHttpClient.post(any(),
              headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response('Not a JSON string', 200));

      expect(
        () => client.notifyTopic(topicName: 'a', title: 'b', body: 'c'),
        throwsA(isA<FcmHubMalformedResponse>()),
      );
    });
  });
}