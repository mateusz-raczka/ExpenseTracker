import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/requests/category_budget_request.dart';
import 'package:flutter_application/models/responses/category_budget_response.dart';
import 'package:flutter_application/services/auth_service.dart';

class CategoryBudgetService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String categoryBudgetGetAllUrl = ApiUrls.categoryBudgetGetAllUrl;
  final String categoryBudgetGetByIdUrl = ApiUrls.categoryBudgetGetByIdUrl;
  final String categoryBudgetAddUrl = ApiUrls.categoryBudgetAddUrl;
  final String categoryBudgetUpdateUrl = ApiUrls.categoryBudgetUpdateUrl;
  final String categoryBudgetDeleteUrl = ApiUrls.categoryBudgetDeleteUrl;

  Future<List<CategoryBudgetResponse>> getAllCategoryBudgets({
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

      final url = '$categoryBudgetGetAllUrl${queryParams.isNotEmpty ? '?$queryParams' : ''}';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => CategoryBudgetResponse.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch category budgets');
      }
    } catch (e) {
      print('Error fetching category budgets: $e');
      return [];
    }
  }

  Future<CategoryBudgetResponse?> getCategoryBudgetById(String id) async {
    try {
      final response = await _authService.authenticatedGetRequest('$categoryBudgetGetByIdUrl$id');

      if (response.statusCode == 200) {
        return CategoryBudgetResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to fetch category budget with ID: $id');
      }
    } catch (e) {
      print('Error fetching category budget by ID: $e');
      return null;
    }
  }

  Future<CategoryBudgetResponse?> createCategoryBudget(CategoryBudgetRequest request) async {
    try {
      final response = await _authService.authenticatedPostRequest(
        categoryBudgetAddUrl,
        body: request.toJson(),
      );

      if (response.statusCode == 200) {
        return CategoryBudgetResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create category budget');
      }
    } catch (e) {
      print('Error creating category budget: $e');
      return null;
    }
  }

  Future<bool> updateCategoryBudget(CategoryBudgetRequest request, String id) async {
    try {
      final response = await _authService.authenticatedPutRequest(
        '$categoryBudgetUpdateUrl$id',
        body: jsonEncode(request.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating category budget: $e');
      return false;
    }
  }

  Future<bool> deleteCategoryBudget(String id) async {
    try {
      final response = await _authService.authenticatedDeleteRequest('$categoryBudgetDeleteUrl$id');
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting category budget: $e');
      return false;
    }
  }
}
