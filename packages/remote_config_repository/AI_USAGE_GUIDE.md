# AI Usage Guide: Remote Config Repository

## Context
This repository manages zero-cost remote feature flags via a JSON file hosted on a CDN (like GitHub Raw). It fetches the JSON, caches it locally for offline support, and provides synchronous getters.

## Architectural Rules for AI Agents

When implementing new feature flags for specific applications based on this starter kit, follow these strict rules:

### 1. Do Not Modify the Client
The `RemoteConfigClient` is purely a JSON fetcher. Do NOT add strongly typed endpoints or models to it. 

### 2. Extending the Repository
When an app requires a specific remote configuration (e.g., `max_free_todos` or `show_holiday_theme`), do NOT modify the core `RemoteConfigRepository` class in the generic package directly if it's app-specific.

Instead, create an extension on `RemoteConfigRepository` in the specific feature's package, or use the `getCustomFlag` method directly in the Bloc.

**Preferred Approach (Bloc implementation):**
```dart
final maxTodos = remoteConfigRepository.getCustomFlag<int>('max_todos', defaultValue: 5);
```

Alternative Approach (Extension in App layer):
```dart
extension CustomAppConfig on RemoteConfigRepository {
  bool get showHolidayTheme => getCustomFlag<bool>('holiday_theme', defaultValue: false);
  int get maxFreeItems => getCustomFlag<int>('max_free_items', defaultValue: 3);
}
```

3. Error Handling
The repository absorbs network failures (RemoteConfigRequestFailure) and falls back to local storage automatically. If an AI writes a Bloc that calls initializeConfig(), it must catch RemoteConfigFailure and handle it gracefully (e.g., bypassing remote config and using default values, never crashing the app).
4. Format of the Remote JSON
The JSON file hosted remotely must be a flat Map<String, dynamic>. Example:
code
JSON
{
  "maintenance_mode": false,
  "minimum_app_version": "1.0.0",
  "update_url": "https://yourapp.com/download",
  "holiday_theme": true,
  "max_free_items": 10
}