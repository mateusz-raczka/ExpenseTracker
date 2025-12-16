import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/requests/settings_update_request.dart';
import 'package:flutter_application/services/auth_service.dart';

class SettingsService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String settingsUpdateUrl = ApiUrls.settingsUpdateUrl;

  Future<bool> updateSettings(SettingsUpdateRequest request, String id) async {
    try {
      final url = '$settingsUpdateUrl$id';

      final response = await _authService.authenticatedPutRequest(
        url,
        body: request.toJson(),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating settings: $e');
      return false;
    }
  }
}