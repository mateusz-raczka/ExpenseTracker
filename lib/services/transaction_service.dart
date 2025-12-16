import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/requests/transaction_create_request.dart';
import 'package:flutter_application/models/requests/transaction_update_request.dart';
import 'package:flutter_application/models/responses/transaction_response.dart';
import 'package:flutter_application/services/auth_service.dart';

class TransactionService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String transactionGetAllUrl = ApiUrls.transactionGetAllUrl;
  final String transactionGetByIdUrl = ApiUrls.transactionGetByIdUrl;
  final String transactionCreateUrl = ApiUrls.transactionCreateUrl;
  final String transactionUpdateUrl = ApiUrls.transactionUpdateUrl;
  final String transactionDeleteUrl = ApiUrls.transactionDeleteUrl;

  Future<List<TransactionResponse>> getAllTransactions({
    String? orderBy,
    bool? descending,
    int? pageNumber,
    int? pageSize,
    String? filter,
  }) async {
    try {
      final queryParams = [
        if (orderBy != null) 'orderBy=$orderBy',
        if (descending != null) 'descending=$descending',
        if (pageNumber != null) 'pageNumber=$pageNumber',
        if (pageSize != null) 'pageSize=$pageSize',
        if (filter != null && filter.isNotEmpty)
          'filter=${Uri.encodeComponent(filter)}',
      ].join('&');

      final url =
          '$transactionGetAllUrl${queryParams.isNotEmpty ? '?$queryParams' : ''}';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList
            .map((json) => TransactionResponse.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to fetch transactions');
      }
    } catch (e) {
      print('Error fetching transactions: $e');
      return [];
    }
  }

  Future<TransactionResponse?> getTransactionById(String id) async {
    try {
      final response = await _authService.authenticatedGetRequest(
        '$transactionGetByIdUrl$id',
      );

      if (response.statusCode == 200) {
        return TransactionResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to fetch transaction with ID: $id');
      }
    } catch (e) {
      print('Error fetching transaction by ID: $e');
      return null;
    }
  }

  Future<TransactionResponse?> createTransaction(
    TransactionCreateRequest request,
  ) async {
    try {
      final response = await _authService.authenticatedPostRequest(
        transactionCreateUrl,
        body: request.toJson(),
      );

      if (response.statusCode == 200) {
        return TransactionResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create transaction');
      }
    } catch (e) {
      print('Error creating transaction: $e');
      return null;
    }
  }

  Future<bool> updateTransaction(
    TransactionUpdateRequest request,
    String id,
  ) async {
    try {
      final response = await _authService.authenticatedPutRequest(
        '$transactionUpdateUrl$id',
        body: jsonEncode(request.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating transaction: $e');
      return false;
    }
  }

  Future<bool> deleteTransaction(String id) async {
    try {
      final response = await _authService.authenticatedDeleteRequest(
        '$transactionDeleteUrl$id',
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting transaction: $e');
      return false;
    }
  }
}
