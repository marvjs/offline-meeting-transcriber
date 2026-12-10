# 🚀 Zero-Cost Infrastructure Starter Kit

Welcome to the **Zero-Cost Infrastructure Starter Kit**. This project is a production-ready, enterprise-grade Flutter foundation designed specifically for **Edge-Computing / Offline-First Applications**. 

The core philosophy is simple: **Maximum Monetization. Zero Server Bills.** 

There is no Firebase, no AWS, and no Supabase. All data processing, machine learning, push notifications, and data storage occur strictly on the user's device. Monetization is driven through intelligently tracked local usage limits, In-App Purchases (RevenueCat), and Google Mobile Ads.

---

## 🤖 AI Builder & Developer Context Guide

**IMPORTANT:** If you are an AI agent (Cursor, Copilot, Gemini) reading this file to understand the codebase, this section dictates your boundaries. **You must strictly adhere to these rules when generating code.**

### The Unidirectional Architecture
Every feature in this app follows a strict, layered Clean Architecture pattern:
`Models -> Client -> Repository -> BLoC -> UI`

1. **Clients (Infrastructure):** Pure Dart interfaces wrapping external SDKs (e.g., ML Kit, Isar, Http). They process raw data and return primitives or generic Maps. **No domain logic belongs here.**
2. **Repositories (Domain):** Injected with Clients and Storage. Handles JSON serialization, domain modeling, usage limit tracking, and mapping Client exceptions to Domain-specific `Failures`.
3. **BLoC (State Management):** Injected with Repositories. Converts UI events into Repository calls, manages monetization triggers, and emits strongly-typed States.
4. **UI (Widgets):** Dumb components. ONLY interacts with the BLoC via Events.

### Strict Coding Standards
1. **No Backend or Auth Logic:** Users are strictly anonymous (`User.anonymous`). Do not generate authentication flows.
2. **Robust Error Handling:** Do NOT use generic `try/catch` throwing standard `Exception`. All Repositories MUST throw custom Failures extending a base class with `EquatableMixin`, and you **MUST** preserve the stack trace using `Error.throwWithStackTrace()`.
3. **Models:** All data models MUST use `equatable` and `json_annotation`.
4. **Localization & UI:** NEVER hardcode strings, colors, or spacing. Use `AppLocalizations.of(context)`, `AppColors`, `AppSpacing`, and `AppButton` variants from the `app_ui` package.

---

## 🧠 Global State & App Bootstrapping

### The `AppBloc` (Global Brain)
The `AppBloc` manages the entire application lifecycle and global state. It is injected at the root and controls:
*   **Routing (`AppStatus`):** Controls the `FlowBuilder` in `AppView`. It seamlessly intercepts the UI to show `AppStatus.onboardingRequired`, `AppStatus.maintenance`, or `AppStatus.updateRequired`.
*   **Network State (`isOffline`):** Listens to `NetworkRepository`. If disconnected, an `OfflineBanner` automatically drops down over the `HomeView`.
*   **Deep Links (`deepLinkUri`):** Captures incoming URLs. The `DeepLinkListener` handles global routing.
*   **Engagement & Reminders:** Tracks app opens to trigger the App Review prompt (4th open), Subscription Overlays (10th open), and Backup Reminders (every 20 opens if no backup in >7 days).

### Bootstrapping (`main.dart`)
The app boots synchronously. It checks `hasCompletedOnboarding` and starts instantly with an anonymous user to prevent UI flashing. `LocalDatabaseClient` automatically resolves to an In-Memory Fake on Flutter Web, or SQLite/Isar on mobile.

---

## 🛠 Features & Capabilities Built-In

This kit comes pre-wired with 8 enterprise features that operate entirely without a backend.

### 1. Domain-Agnostic Local Database (`LocalDatabaseClient`)
*   **How it works:** A unified NoSQL-style document store interface. Mobile uses **SQLite** (or Isar), Web uses a **Fake** in-memory map. 
*   **Usage:** Repositories pass a `collection` string and a `Map<String, dynamic>`. The JSON map **MUST** contain a unique `id` key. The client handles upserts natively.

### 2. Encrypted Data Backup & Restore (`DataBackupRepository`)
*   **How it works:** Prevents data loss for edge apps. Exports specified database collections to a single JSON file.
*   **Security:** Uses **AES-GCM (Authenticated Encryption)** via `EncryptionClient` with an app-level seamless secret key. If a user tampers with the backup file, decryption fails instantly, protecting app logic.
*   **Flow:** Uses `FilePickerClient` (Web-safe binary picking) and `ShareLauncher` (Native Share Sheet) to export/import the `.backup` payload.

### 3. Edge Push Notifications (`NotificationsRepository`)
*   **How it works:** Infinite retention marketing without FCM or APNs. Powered by `flutter_local_notifications`.
*   **Flow:** When the app enters the background (`AppLifecycleState.paused`), `AppBloc` schedules a "We miss you" local alarm for 3 days in the future. If the app is resumed, the alarm is instantly canceled.

### 4. Zero-Cost Remote Config (`RemoteConfigRepository`)
*   **How it works:** Fetches feature flags from a raw GitHub JSON URL using `RemoteConfigClient`. Caches data locally for offline support.
*   **Global Overrides:** Supports `maintenance_mode` and `minimum_app_version`. `AppBloc` reads these and will globally lock the app with a full-screen block if required.
*   **Usage:** Repositories/Blocs can read generic flags via `getCustomFlag<T>('key', defaultValue)`.

### 5. On-Device Machine Learning (`MachineLearningClient`)
*   **How it works:** Google ML Kit integration for offline AI capabilities.
*   **Capabilities:** OCR (Text Extraction) and Image Labeling (Tag extraction based on confidence thresholds). 
*   **Usage:** The Client returns raw Strings/Lists. The parsing (e.g., regex for receipt scanning) happens strictly in the consuming Feature Repository.

### 6. External Deep Linking (`DeepLinkRepository`)
*   **How it works:** Captures App Links, Universal Links, and custom schemes.
*   **Rules:** Deep links are for **EXTERNAL ENTRY ONLY** (e.g., callbacks from web gateways, email links). Never use them for internal routing.
*   **Flow:** Emits to `AppBloc`. Processed globally by `DeepLinkListener` which consumes the URI, routes the user via `Navigator`, and clears the URI state.

### 7. Monetization Engine (Ads & IAP)
*   **RevenueCat (`PurchaseRepository`):** Handles anonymous subscription syncing. Triggers `PurchaseDelivered` upon successful validation.
*   **Google Ads (`FullScreenAdsBloc`):** Pre-loads Interstitial and Rewarded ads. `AdsConsentClient` runs during Onboarding to ensure GDPR/ATT compliance before tracking begins.
*   **App Review (`AppReviewClient`):** Natively prompts the user for a 5-star review at the optimal engagement moment (Open #4 for non-subscribers).

### 8. Smart Support System
*   **How it works:** Generates diagnostic emails using `EmailLauncher` and `PackageInfoClient`.
*   **Flow:** Pre-fills an email with device OS, App Version, and formatting, bypassing the need for cloud-based error reporting platforms.

---

## 🏗 How to Build a New Feature

When building a new feature (e.g., an "Article Reader" or "Expense Tracker"), you must follow this exact template to hook into the monetization and architectural standards.

### Step 1: The Storage & Limits Wrapper
Because this app relies on local monetization, core actions MUST be metered. Create a `[feature]_storage.dart` wrapping the `PersistentStorage` interface.
```dart
abstract class FeatureStorageKeys {
  static const usageCount = '__feature_usage_count_key__';
  static const usageResetAt = '__feature_usage_reset_at_key__';
}
// Implement fetch/set methods for count and resetAt (DateTime).
```

### Step 2: The Failures
Create `[feature]_failures.dart`.
```dart
abstract class FeatureFailure with EquatableMixin implements Exception {
  const FeatureFailure(this.error);
  final Object error;
  @override
  List<Object> get props => [error];
}
class PerformActionFailure extends FeatureFailure { const PerformActionFailure(super.error); }
```

### Step 3: The Repository
Inject the necessary clients (`LocalDatabaseClient`, etc.) and your new `FeatureStorage`. Wrap everything in try/catch.
```dart
class FeatureRepository {
  // ... constructor injecting clients & storage ...

  Future<void> performCoreAction(FeatureModel model) async {
    try {
      // 1. Business Logic
      await _localDatabaseClient.update(collection: 'features', id: model.id, data: model.toJson());
      
      // 2. Mandatory Usage Increment
      final current = await _storage.fetchUsageCount();
      await _storage.setUsageCount(current + 1);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(PerformActionFailure(error), stackTrace);
    }
  }
}
```

### Step 4: The BLoC (Enforcing Limits)
Inside your feature's BLoC, check the usage limits BEFORE performing the action. If the limit is reached, trigger an Ad or a Paywall.
```dart
  Future<void> _onActionRequested(ActionRequested event, Emitter<State> emit) async {
    final usage = await _repository.fetchUsageCount();
    final isSubscribed = _appBloc.state.isUserSubscribed; // Assuming AppBloc is injected

    if (usage >= _remoteConfigRepo.getCustomFlag<int>('daily_limit', defaultValue: 5) && !isSubscribed) {
      // Emit a state that tells the UI to show a Rewarded Ad or Paywall Modal
      return emit(state.copyWith(status: FeatureStatus.limitReached));
    }
    
    // Proceed with action...
  }
```

### Step 5: The UI
Build the UI using `app_ui` components. Do not use Scaffold for main tabs. Use `AppLocalizations.of(context)` for all text.

---

## 🎨 UI & Design System (`app_ui`)

This project uses a dedicated `app_ui` package for absolute visual consistency.

*   **Colors:** `AppColors.darkAqua` (Accent), `AppColors.blue` (Primary), `AppColors.secondary`, `AppColors.surface2`.
*   **Spacing:** `AppSpacing.xxs`, `AppSpacing.xs`, `AppSpacing.sm`, `AppSpacing.md`, `AppSpacing.lg`, `AppSpacing.xlg`, `AppSpacing.xxlg`, `AppSpacing.xxxlg`.
*   **Typography:** Default is `NotoSansDisplay`. For long-form text/articles, wrap the widget tree in `ContentThemeOverrideBuilder` to switch to `NotoSerif`.
*   **Buttons:** `AppButton.darkAqua()`, `AppButton.blueDress()`, `AppButton.redWine()`, `AppButton.smallTransparent()`.
*   **Scaffolding:** Mobile, Tablet, and Desktop responsiveness is handled automatically by `AdaptiveScaffold` in the `HomeView`.

## 📁 Package Map

```text
packages/
 ├── ads_consent_client/         # Admob GDPR/ATT consent
 ├── app_review_client/          # Native Store Review prompt
 ├── app_ui/                     # Design System & Widgets
 ├── data_backup_repository/     # Encryption, Export/Import
 ├── deep_link_client/           # app_links wrapper
 ├── deep_link_repository/       # External link routing stream
 ├── email_launcher/             # Diagnostic support emails
 ├── encryption_client/          # AES-GCM (encrypt)
 ├── file_picker_client/         # Web-safe binary file picker
 ├── local_database_client/      # Domain-agnostic DB Interface
 │   └── sqlite_local_database/  # Concrete SQLite implementation
 ├── network_client/             # connectivity_plus wrapper
 ├── network_repository/         # Offline stream & logic
 ├── notifications_client/       # Edge Push (flutter_local_notifications)
 ├── notifications_repository/   # Retention scheduling logic
 ├── package_info_client/        # App version and metadata
 ├── permission_client/          # OS-level permission requests
 ├── purchase_client/            # RevenueCat wrapper
 ├── purchase_repository/        # Subscriptions & Paywall streams
 ├── remote_config_client/       # GitHub JSON HTTP client
 ├── remote_config_repository/   # Feature flags, Maintenance, Cache
 ├── share_launcher/             # Native share sheet
 ├── storage/                    # Persistent K/V storage
 └── user_repository/            # Onboarding state, engagement tracking
```