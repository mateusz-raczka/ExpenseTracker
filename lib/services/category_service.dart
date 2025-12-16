import 'dart:convert';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/responses/category_response.dart';
import 'package:flutter_application/models/requests/category_create_request.dart';
import 'package:flutter_application/models/requests/category_update_request.dart';
import 'package:flutter_application/services/auth_service.dart';

class CategoryService {
  final AuthService _authService = AuthService();
  final String baseUrl = ApiUrls.baseUrl;
  final String categoryGetAllUrl = ApiUrls.categoryGetAllUrl;
  final String categoryGetByIdUrl = ApiUrls.categoryGetByIdUrl;
  final String categoryCreateUrl = ApiUrls.categoryCreateUrl;
  final String categoryUpdateUrl = ApiUrls.categoryUpdateUrl;
  final String categoryDeleteUrl = ApiUrls.categoryDeleteUrl;

  Future<List<CategoryResponse>> getAllCategories({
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

      final url = '$categoryGetAllUrl${queryParams.isNotEmpty ? '?$queryParams' : ''}';
      final response = await _authService.authenticatedGetRequest(url);

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => CategoryResponse.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch categories');
      }
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  Future<CategoryResponse?> getCategoryById(String id) async {
    try {
      final response = await _authService.authenticatedGetRequest('$categoryGetByIdUrl$id');
      if (response.statusCode == 200) {
        return CategoryResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to fetch category with ID: $id');
      }
    } catch (e) {
      print('Error fetching category by ID: $e');
      return null;
    }
  }

  Future<CategoryResponse?> createCategory(CategoryCreateRequest request) async {
    try {
      final response = await _authService.authenticatedPostRequest(
        categoryCreateUrl,
        body: jsonEncode(request.toJson()),
      );
      if (response.statusCode == 200) {
        return CategoryResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create category');
      }
    } catch (e) {
      print('Error creating category: $e');
      return null;
    }
  }

  Future<bool> updateCategory(CategoryUpdateRequest request, String id) async {
    try {
      final response = await _authService.authenticatedPutRequest(
        '$categoryUpdateUrl$id',
        body: jsonEncode(request.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating category: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(String id) async {
    try {
      final response = await _authService.authenticatedDeleteRequest('$categoryDeleteUrl$id');
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting category: $e');
      return false;
    }
  }
}