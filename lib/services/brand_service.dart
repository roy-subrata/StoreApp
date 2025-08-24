import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/services/api_config.dart';

class PagedBrandResponse {
  final List<Brand> data;
  final int total;
  final int page;
  final int pageSize;

  PagedBrandResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PagedBrandResponse.fromJson(Map<String, dynamic> json) {
    return PagedBrandResponse(
      data: (json['data'] as List).map((item) => Brand.fromJson(item)).toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['pageSize'],
    );
  }
}

class Brand {
  final String id;
  final String name;

  Brand({required this.id, required this.name});

  factory Brand.fromJson(Map<String, dynamic> json) =>
      Brand(id: json['id'], name: json['name']);

  factory Brand.empty() => Brand(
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

class BrandService {
  static String baseUrl = ApiConfig.brand;

  final http.Client client = http.Client();

  Future<PagedBrandResponse> fetchBrands({
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      '$baseUrl?search=$search&page=$page&pageSize=$pageSize',
    );

    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load brands');
    }

    return PagedBrandResponse.fromJson(jsonDecode(response.body));
  }

  Future<Brand> fetchBrandById(String id) async {
    final response = await client.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load brand');
    }
    return Brand.fromJson(json.decode(response.body));
  }

  Future<Brand> addBrand(String brandName) async {
    final response = await client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': brandName}),
    );
    return Brand.fromJson(jsonDecode(response.body));
  }

  Future<void> updateBrand(String id, Brand brand) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(brand.toPutJson()),
    );
  }

  /// Delete a brand
  Future<void> deleteBrand(String? id) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.delete(uri);
  }
}
