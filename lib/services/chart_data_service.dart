import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/responses/chart_data_response.dart';
import 'package:flutter_application/services/auth_service.dart';

class ChartService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String chartGetDataUrl = ApiUrls.chartGetDataUrl;

  Future<ChartDataResponse?> getChartData(String periodType, String targetCurrencyCode) async {
    try {
      final url = '$chartGetDataUrl$periodType?targetCurrencyTypeId=$targetCurrencyCode';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        return ChartDataResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to fetch chart data for period: $periodType');
      }
    } catch (e) {
      print('Error fetching chart data: $e');
      return null;
    }
  }
}