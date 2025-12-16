import 'package:flutter_application/models/requests/login_request.dart';
import 'package:flutter_application/models/requests/register_request.dart';  // Import register_request.dart
import 'package:flutter_application/models/requests/refresh_request.dart';  // Import refresh_request.dart
import 'package:flutter_application/models/responses/settings_response.dart';
import 'package:flutter_application/models/responses/token_response.dart';
import 'package:flutter_application/models/responses/auth_response.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_application/services/secure_storage_service.dart';
import 'package:flutter_application/constants/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String baseUrl = ApiUrls.baseUrl;
  final String loginUrl = ApiUrls.loginUrl;
  final String registerUrl = ApiUrls.registerUrl;
  final String refreshTokenUrl = ApiUrls.refreshTokenUrl;
  final SecureStorageService _secureStorageService = SecureStorageService();

  Future<TokenResponse?> _getAccessToken() async {
    return await _secureStorageService.getAccessToken();
  }

  Future<TokenResponse?> _getRefreshToken() async {
    return await _secureStorageService.getRefreshToken();
  }

  Future<void> _storeTokens(TokenResponse accessToken, TokenResponse refreshToken) async {
    await _secureStorageService.storeTokens(accessToken, refreshToken);
  }

  Future<bool> login(String email, String password) async {
    final url = Uri.parse('$baseUrl$loginUrl');
    final loginRequest = LoginRequest(email: email, password: password);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(loginRequest.toJson()),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await _storeTokens(authResponse.accessToken, authResponse.refreshToken);
      _storeUserSettings(authResponse.settings);
      return true;
    } else {
      return false;
    }
  }

  Future<bool> register(String userName, String email, String password) async {
    final url = Uri.parse('$baseUrl$registerUrl');
    final registerRequest = RegisterRequest(userName: userName, email: email, password: password);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(registerRequest.toJson()),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await _storeTokens(authResponse.accessToken, authResponse.refreshToken);
      _storeUserSettings(authResponse.settings);
      return true;
    } else {
      return false;
    }
  }

  void _storeUserSettings(SettingsResponse settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currencyId', settings.currencyType.id);
    await prefs.setString('currencyName', settings.currencyType.name);
    await prefs.setString('settingsId', settings.id);
  }

  Future<AuthResponse?> _refreshAccessToken() async {
    final refreshToken = await _getRefreshToken();
    final accessToken = await _getAccessToken();

    if (refreshToken == null || accessToken == null) {
      return null;
    }

    final refreshRequest = RefreshRequest(
      accessToken: accessToken.value,
      refreshToken: refreshToken.value,
    );

    final url = Uri.parse('$baseUrl$refreshTokenUrl');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(refreshRequest.toJson()),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await _storeTokens(authResponse.accessToken, authResponse.refreshToken);
      return authResponse;
    } else {
      return null;
    }
  }

  Future<http.Response> _authenticatedRequest(
    String method,
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
  }) async {
    TokenResponse? accessToken = await _getAccessToken();

    if (accessToken == null || accessToken.expireDate.isBefore(DateTime.now())) {
      AuthResponse? auth = await _refreshAccessToken();
      if (auth == null) {
        throw Exception("Unable to refresh access token");
      }
      accessToken = auth.accessToken;
    }

    final url = Uri.parse('$baseUrl$endpoint');
    final authHeaders = {
      'Authorization': 'Bearer ${accessToken.value}',
      'Content-Type': 'application/json',
      ...?headers,
    };

    switch (method.toUpperCase()) {
      case 'GET':
        return await http.get(url, headers: authHeaders);
      case 'POST':
        return await http.post(url, headers: authHeaders, body: jsonEncode(body));
      case 'PUT':
        return await http.put(url, headers: authHeaders, body: jsonEncode(body));
      case 'DELETE':
        return await http.delete(url, headers: authHeaders);
      default:
        throw Exception("Invalid HTTP method: $method");
    }
  }

  Future<http.Response> authenticatedGetRequest(String endpoint) =>
      _authenticatedRequest('GET', endpoint);

  Future<http.Response> authenticatedPostRequest(String endpoint, {Object? body}) =>
      _authenticatedRequest('POST', endpoint, body: body);

  Future<http.Response> authenticatedPutRequest(String endpoint, {Object? body}) =>
      _authenticatedRequest('PUT', endpoint, body: body);

  Future<http.Response> authenticatedDeleteRequest(String endpoint) =>
      _authenticatedRequest('DELETE', endpoint);
}
