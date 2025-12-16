import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_application/models/responses/token_response.dart';  // Assuming you have Token class in models

class SecureStorageService {
  final FlutterSecureStorage _storage = FlutterSecureStorage();
  final String _accessTokenKey = "accessToken";
  final String _accessTokenExpirationKey = "accessTokenExpiration";
  final String _refreshTokenKey = "refreshToken";
  final String _refreshTokenExpirationKey = "refreshTokenExpiration";

  Future<void> saveToSecureStorage(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<TokenResponse?> getAccessToken() async {
    final accessTokenValue = await _storage.read(key: _accessTokenKey);
    final accessTokenExpiration = await _storage.read(key: _accessTokenExpirationKey);

    if (accessTokenValue == null || accessTokenExpiration == null) {
      return null;
    }

    return TokenResponse(
      value: accessTokenValue,
      expireDate: DateTime.parse(accessTokenExpiration),
    );
  }

  Future<TokenResponse?> getRefreshToken() async {
    final refreshTokenValue = await _storage.read(key: _refreshTokenKey);
    final refreshTokenExpiration = await _storage.read(key: _refreshTokenExpirationKey);

    if (refreshTokenValue == null || refreshTokenExpiration == null) {
      return null;
    }

    return TokenResponse(
      value: refreshTokenValue,
      expireDate: DateTime.parse(refreshTokenExpiration),
    );
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  Future<void> storeTokens(TokenResponse accessToken, TokenResponse refreshToken) async {
    await _storage.write(key: _accessTokenKey, value: accessToken.value);
    await _storage.write(key: _accessTokenExpirationKey, value: accessToken.expireDate.toIso8601String());
    await _storage.write(key: _refreshTokenKey, value: refreshToken.value);
    await _storage.write(key: _refreshTokenExpirationKey, value: refreshToken.expireDate.toIso8601String());
  }
}
