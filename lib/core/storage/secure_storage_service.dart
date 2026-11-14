import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUser = 'cached_user';

  // Memory fallback cache
  final Map<String, String> _memCache = {};

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _memCache[_keyAccessToken] = accessToken;
    _memCache[_keyRefreshToken] = refreshToken;
    try {
      await _storage.write(key: _keyAccessToken, value: accessToken);
      await _storage.write(key: _keyRefreshToken, value: refreshToken);
    } catch (_) {}
  }

  Future<String?> getAccessToken() async {
    if (_memCache.containsKey(_keyAccessToken)) {
      return _memCache[_keyAccessToken];
    }
    try {
      final token = await _storage.read(key: _keyAccessToken);
      if (token != null) _memCache[_keyAccessToken] = token;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getRefreshToken() async {
    if (_memCache.containsKey(_keyRefreshToken)) {
      return _memCache[_keyRefreshToken];
    }
    try {
      final token = await _storage.read(key: _keyRefreshToken);
      if (token != null) _memCache[_keyRefreshToken] = token;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(Map<String, dynamic> userMap) async {
    final str = jsonEncode(userMap);
    _memCache[_keyUser] = str;
    try {
      await _storage.write(key: _keyUser, value: str);
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> getUser() async {
    String? str = _memCache[_keyUser];
    if (str == null) {
      try {
        str = await _storage.read(key: _keyUser);
      } catch (_) {}
    }
    if (str != null) {
      try {
        return jsonDecode(str) as Map<String, dynamic>;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<void> clearAll() async {
    _memCache.clear();
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}
