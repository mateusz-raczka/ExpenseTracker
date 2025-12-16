import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/responses/currency_type_response.dart';
import 'package:flutter_application/services/auth_service.dart';

class CurrencyTypeService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String currencyTypeGetAllUrl = ApiUrls.currencyTypeGetAllUrl;

  Future<List<CurrencyTypeResponse>> getAllCurrencyTypes({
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

      final url = '$currencyTypeGetAllUrl${queryParams.isNotEmpty ? '?$queryParams' : ''}';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => CurrencyTypeResponse.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch currency types');
      }
    } catch (e) {
      print('Error fetching currency types: $e');
      return [];
    }
  }
}