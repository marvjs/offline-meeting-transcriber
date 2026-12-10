import 'dart:convert';

import 'package:remote_config_client/remote_config_client.dart';
import 'package:remote_config_repository/src/remote_config_failures.dart';
import 'package:storage/storage.dart';

class RemoteConfigRepository {
  RemoteConfigRepository({
    required RemoteConfigClient remoteConfigClient,
    required Storage storage,
  })  : _remoteConfigClient = remoteConfigClient,
        _storage = storage;

  final RemoteConfigClient _remoteConfigClient;
  final Storage _storage;

  static const _storageKey = '__remote_config_cache_key__';
  Map<String, dynamic> _configCache = {};

  /// Fetches the latest config from the edge and caches it locally.
  /// If offline, it loads the last known config from storage.
  Future<void> initializeConfig() async {
    try {
      // 1. Load the fallback cache first for instant startup
      final cachedString = await _storage.read(key: _storageKey);
      if (cachedString != null) {
        _configCache = json.decode(cachedString) as Map<String, dynamic>;
      }

      // 2. Attempt to fetch fresh data from the network
      final freshConfig = await _remoteConfigClient.fetchConfig();
      _configCache = freshConfig;

      // 3. Save to persistent storage
      await _storage.write(
        key: _storageKey,
        value: json.encode(freshConfig),
      );
    } on RemoteConfigRequestFailure catch (error, stackTrace) {
      // If we have a cached version, swallow network errors so the app works offline.
      if (_configCache.isEmpty) {
        Error.throwWithStackTrace(FetchRemoteConfigFailure(error), stackTrace);
      }
    } on RemoteConfigMalformedResponse catch (error, stackTrace) {
      Error.throwWithStackTrace(FetchRemoteConfigFailure(error), stackTrace);
    } catch (error, stackTrace) {
      if (_configCache.isEmpty) {
        Error.throwWithStackTrace(FetchRemoteConfigFailure(error), stackTrace);
      }
    }
  }

  // --- UNIVERSAL ZERO-COST APP CONFIGS ---

  bool get isMaintenanceMode => _configCache['maintenance_mode'] as bool? ?? false;
  String? get minimumAppVersion => _configCache['minimum_app_version'] as String?;
  String? get updateUrl => _configCache['update_url'] as String?;

  // --- GENERIC FEATURE FLAGS (For Future Custom Apps) ---

  /// Retrieves a custom feature flag from the remote config.
  /// Example: getCustomFlag<bool>('is_promo_active', defaultValue: false);
  T getCustomFlag<T>(String key, {required T defaultValue}) {
    if (!_configCache.containsKey(key)) return defaultValue;
    final value = _configCache[key];
    if (value is T) return value;
    return defaultValue;
  }
}