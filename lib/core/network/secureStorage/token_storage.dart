import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keys
const _kAccessToken  = 'access_token';
const _kRefreshToken = 'refresh_token'; // set once at login, never overwritten

class TokenStorage {
  static const _storage = FlutterSecureStorage();

  // ─── Write ────────────────────────────────────────────────────────────────

  /// Called ONLY on successful login.
  /// Stores both tokens; the refresh token is the long-lived one from login.
  static Future<void> saveLoginTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken,  value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
    ]);
  }

  /// Called after every silent token refresh.
  /// Only the access token is updated — the login refresh token stays as-is.
  static Future<void> updateAccessToken(String accessToken) async {
    await _storage.write(key: _kAccessToken, value: accessToken);
  }

  // ─── Read ─────────────────────────────────────────────────────────────────

  static Future<String?> getAccessToken()  async =>
      _storage.read(key: _kAccessToken);

  /// Returns the original login refresh token — never replaced after login.
  static Future<String?> getRefreshToken() async =>
      _storage.read(key: _kRefreshToken);

  // ─── Clear ────────────────────────────────────────────────────────────────

  static Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
    ]);
  }
}