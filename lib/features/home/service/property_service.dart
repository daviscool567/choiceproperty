import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category_model.dart';
import '../models/property_model.dart';

class PropertyService {
  static const String baseUrl =
      'https://1stchoice-api-production.up.railway.app';

  // Fetch categories from the endpoint you provided
  Future<List<CategoryModel>> fetchCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/apartment-categories'),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 Fetching categories - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = json.decode(response.body);
        final List<dynamic> categoriesJson =
            decoded['data']?['categories'] ?? [];

        print('✅ Found ${categoriesJson.length} categories');
        return categoriesJson
            .map((json) => CategoryModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching categories: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<List<PropertyModel>> fetchProperties({
    int page = 1,
    int limit = 10,
    String? categoryId,
  }) async {
    try {
      String url = '$baseUrl/apartments?page=$page&limit=$limit';
      if (categoryId != null && categoryId != 'All') {
        url += '&category=$categoryId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 Fetching apartments - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = json.decode(response.body);
        final List<dynamic> propertiesJson = decoded['data']?['data'] ?? [];

        return propertiesJson
            .map((json) => PropertyModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load apartments: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching apartments: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<List<PropertyModel>> searchProperties(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/apartments/search?q=${Uri.encodeComponent(query)}'),
        headers: {'Content-Type': 'application/json'},
      );

      print(
        '🔍 Searching apartments: "$query" - Status: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = json.decode(response.body);
        final List<dynamic> propertiesJson = decoded['data']?['data'] ?? [];

        return propertiesJson
            .map((json) => PropertyModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Search error: $e');
      throw Exception('Search error: $e');
    }
  }

  Future<PropertyModel> getPropertyById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/apartments/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      print('🏠 Fetching apartment by ID - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = json.decode(response.body);
        return PropertyModel.fromJson(decoded['data'] ?? decoded);
      } else {
        throw Exception('Failed to load apartment');
      }
    } catch (e) {
      throw Exception('Error loading apartment: $e');
    }
  }
}
