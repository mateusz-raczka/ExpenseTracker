import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/responses/period_type_response.dart';
import 'package:flutter_application/services/auth_service.dart';

class PeriodTypeService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String periodTypeGetAllUrl = ApiUrls.periodTypeGetAllUrl;

  Future<List<PeriodTypeResponse>> getAllPeriodTypes({
    String? orderBy,
    int? pageNumber,
    int? pageSize,
  }) async {
    try {
      final queryParams = [
        if (orderBy != null) 'orderBy=$orderBy',
        if (pageNumber != null) 'pageNumber=$pageNumber',
        if (pageSize != null) 'pageSize=$pageSize',
      ].join('&');

      final url = '$periodTypeGetAllUrl${queryParams.isNotEmpty ? '?$queryParams' : ''}';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => PeriodTypeResponse.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch period types');
      }
    } catch (e) {
      print('Error fetching period types: $e');
      return [];
    }
  }
}
