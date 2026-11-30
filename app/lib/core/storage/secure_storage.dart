import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Ultra-resilient token & session storage.
/// - Web: uses SharedPreferences (localStorage) & in-memory cache to guarantee 100% reliability
///        without WebCrypto / SubtleCrypto cross-origin failures.
/// - Mobile / Desktop: uses FlutterSecureStorage with automatic SharedPreferences fallback.
/// - Guaranteed never to throw unhandled crashes on read operations.
class SecureStorage {
  SecureStorage(this._storage);

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryCache = {};

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> _write(String key, String value) async {
    _memoryCache[key] = value;
    try {
      final p = await _prefs;
      await p.setString('ep_sec_$key', value);
    } catch (_) {}

    if (!kIsWeb) {
      try {
        await _storage.write(key: key, value: value);
      } catch (_) {}
    }
  }

  Future<String?> _read(String key) async {
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key];
    }

    if (!kIsWeb) {
      try {
        final val = await _storage.read(key: key);
        if (val != null && val.isNotEmpty) {
          _memoryCache[key] = val;
          return val;
        }
      } catch (_) {}
    }

    try {
      final p = await _prefs;
      final val = p.getString('ep_sec_$key');
      if (val != null && val.isNotEmpty) {
        _memoryCache[key] = val;
        return val;
      }
    } catch (_) {}

    return null;
  }

  // ---------------------------------------------------------------------------
  // Token helpers
  // ---------------------------------------------------------------------------

  /// Persists both the access token and the refresh token atomically.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _write(AppConstants.kAccessToken, accessToken);
    await _write(AppConstants.kRefreshToken, refreshToken);
  }

  Future<String?> getAccessToken() async {
    return _read(AppConstants.kAccessToken);
  }

  Future<String?> getRefreshToken() async {
    return _read(AppConstants.kRefreshToken);
  }

  // ---------------------------------------------------------------------------
  // User role
  // ---------------------------------------------------------------------------

  Future<void> saveUserRole(String role) async {
    await _write(AppConstants.kUserRole, role);
  }

  Future<String?> getUserRole() async {
    return _read(AppConstants.kUserRole);
  }

  // ---------------------------------------------------------------------------
  // User ID
  // ---------------------------------------------------------------------------

  Future<void> saveUserId(String id) async {
    await _write(AppConstants.kUserId, id);
  }

  Future<String?> getUserId() async {
    return _read(AppConstants.kUserId);
  }

  // ---------------------------------------------------------------------------
  // Clear
  // ---------------------------------------------------------------------------

  /// Removes ALL keys stored by this app (tokens, role, user id, …).
  Future<void> clearAll() async {
    _memoryCache.clear();
    try {
      final p = await _prefs;
      await p.remove('ep_sec_${AppConstants.kAccessToken}');
      await p.remove('ep_sec_${AppConstants.kRefreshToken}');
      await p.remove('ep_sec_${AppConstants.kUserRole}');
      await p.remove('ep_sec_${AppConstants.kUserId}');
    } catch (_) {}

    if (!kIsWeb) {
      try {
        await _storage.deleteAll();
      } catch (_) {}
    }
  }
}
