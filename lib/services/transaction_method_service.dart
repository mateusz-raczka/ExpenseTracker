import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/responses/transaction_method_response.dart';
import 'package:flutter_application/services/auth_service.dart';

class TransactionMethodService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String transactionMethodGetAllUrl = ApiUrls.transactionMethodGetAllUrl;

  Future<List<TransactionMethodResponse>> getAllTransactionMethods({
    String? orderBy,
    bool? descending,
    int? pageNumber,
    int? pageSize,
  }) async {
    try {
      final queryParams = [
        if (orderBy != null) 'orderBy=$orderBy',
        if (descending != null) 'descending=$descending',
        if (pageNumber != null) 'pageNumber=$pageNumber',
        if (pageSize != null) 'pageSize=$pageSize',
      ].join('&');

      final url = '$transactionMethodGetAllUrl${queryParams.isNotEmpty ? '?$queryParams' : ''}';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => TransactionMethodResponse.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch transaction methods');
      }
    } catch (e) {
      print('Error fetching transaction methods: $e');
      return [];
    }
  }
}