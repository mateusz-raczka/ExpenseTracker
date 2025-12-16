import 'token_response.dart';
import 'user_response.dart';
import 'settings_response.dart';

class AuthResponse {
  final UserResponse user;
  final TokenResponse accessToken;
  final TokenResponse refreshToken;
  final SettingsResponse settings;

  AuthResponse({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.settings,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: UserResponse.fromJson(json['user']),
      accessToken: TokenResponse.fromJson(json['accessToken']),
      refreshToken: TokenResponse.fromJson(json['refreshToken']),
      settings: SettingsResponse.fromJson(json['settings']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken.toJson(),
      'refreshToken': refreshToken.toJson(),
      'settings': settings.toJson(),
    };
  }
}