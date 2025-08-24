import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/services/api_config.dart';

class PagedCategoryResponse {
  final List<Category> data;
  final int total;
  final int page;
  final int pageSize;

  PagedCategoryResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PagedCategoryResponse.fromJson(Map<String, dynamic> json) {
    return PagedCategoryResponse(
      data: (json['data'] as List)
          .map((item) => Category.fromJson(item))
          .toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['pageSize'],
    );
  }
}

class Category {
  final String id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(id: json['id'], name: json['name']);

factory Category.empty() => Category(
    id: '',
    name: ''
  );

  Map<String, dynamic> toPostJson() {
    return {'name': name};
  }

  Map<String, dynamic> toPutJson() {
    return {'id': id, 'name': name};
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

List<Category> categoryFromJson(String str) =>
    List<Category>.from(json.decode(str).map((x) => Category.fromJson(x)));

class CategoryService {
  final String baseUrl = ApiConfig.category;
  final http.Client client = http.Client();

  /// Get all categories
  Future<PagedCategoryResponse> fetchCategories({
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      '$baseUrl?search=$search&page=$page&pageSize=$pageSize',
    );
    final response = await client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }
    return PagedCategoryResponse.fromJson(jsonDecode(response.body));
  }

  /// Get a category by ID
  Future<Category> fetchItemById(String id) async {
    final response = await client.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load category');
    }
    return Category.fromJson(jsonDecode(response.body));
  }

  Future<Category> addCategory(String categoryName) async {
    final response = await client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': categoryName}),
    );
    return Category.fromJson(jsonDecode(response.body));
  }

  Future<void> updateCategory(String id, Category category) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(category.toPutJson()),
    );
  }

  /// Delete a category
  Future<void> deleteCategory(String id) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.delete(uri);
  }
}
