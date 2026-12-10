Here is the official `README.md` for your `fcm_hub_client` Dart package. It is concise, strictly typed, and directly shows developers how to wire it into their Repositories and BLoCs.

***

# fcm_hub_client

A pure Dart API client for communicating with the centralized $0 FCM-HUB infrastructure. This package allows Flutter apps to securely trigger topic-based, relational, or direct push notifications without requiring Firebase Cloud Functions or a Blaze plan.

## Setup & Initialization

Initialize the client at the root of your application (e.g., in `main.dart` or your dependency injection setup). It requires an `ApiKeyProvider` to securely fetch the tenant's API key at runtime.

```dart
import 'package:fcm_hub_client/fcm_hub_client.dart';

// Securely fetch your API key (e.g., from Firebase Remote Config)
Future<String?> provideApiKey() async => 'your-secret-tenant-api-key';

final fcmHubClient = FcmHubClient(
  baseUrl: 'https://godmode.pythonanywhere.com',
  tenantSlug: 'my-social-app',
  apiKeyProvider: provideApiKey,
);
```
*(For local testing, use `FcmHubClient.localhost(...)` which defaults to `10.0.2.2:8000` for the Android emulator).*

---

## Architecture Integration (Repository & BLoC)

This client is designed to be injected into your **Repository layer**, abstracting the raw API calls away from your state management (BLoC/Cubit).

### 1. The Repository Layer
Your repository uses the client's three core methods (`notifyTopic`, `notifyRelational`, `notifyDirect`) depending on the feature.

```dart
class NotificationRepository {
  NotificationRepository({required FcmHubClient fcmHubClient})
      : _fcmHubClient = fcmHubClient;

  final FcmHubClient _fcmHubClient;

  /// Example 1: General categories (Zero Firestore reads)
  Future<void> sendBreakingNews(String headline) async {
    await _fcmHubClient.notifyTopic(
      topicName: 'breaking_news',
      title: 'Breaking News',
      body: headline,
    );
  }

  /// Example 2: Social Media Scale (Separated Tokens & Relationships)
  Future<void> notifyFollowers(String businessId, String postTitle) async {
    await _fcmHubClient.notifyRelational(
      relationshipPath: 'businesses/$businessId/followers',
      title: 'New Post!',
      body: postTitle,
    );
  }
}
```

### 2. The BLoC / Cubit Layer
Your BLoCs trigger the repository methods *after* a successful database write, and handle the package's strongly-typed exceptions.

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fcm_hub_client/fcm_hub_client.dart';

class PostCubit extends Cubit<PostState> {
  PostCubit(this._repository) : super(const PostInitial());

  final NotificationRepository _repository;

  Future<void> publishPost(String businessId, String content) async {
    emit(const PostLoading());
    try {
      // 1. Write the post to Firestore
      await _uploadToFirestore(businessId, content);

      // 2. Trigger the push notifications
      await _repository.notifyFollowers(businessId, content);

      emit(const PostSuccess());
      
    } on FcmHubRequestFailure catch (e) {
      // API rejected the request (e.g., 400 Bad Request, 401 Unauthorized)
      emit(PostFailure('Hub Error ${e.statusCode}: ${e.body}'));
      
    } on FcmHubMalformedResponse catch (e) {
      // API returned non-JSON (e.g., HTML server crash page)
      emit(PostFailure('Failed to parse response: ${e.error}'));
      
    } catch (e) {
      // Standard network/Firestore errors
      emit(PostFailure('Unexpected error: $e'));
    }
  }
}
```

---

## API Reference

### `notifyTopic()`
Best for broad categories (e.g., News, App Updates). No Firestore reads required. Target maximum: Unlimited.

### `notifyRelational()`
Best for scalable social networks. Reads user IDs from a `relationshipPath`, then efficiently batches reads from a central `usersCollection` to get device tokens. 
*Note: Uses `__name__` as the default `userIdField` to read the document ID as the User ID.*

### `notifyDirect()`
Best for small apps. Reads tokens directly from the provided `collectionPath`. Minimum setup, but duplicates tokens in the database.