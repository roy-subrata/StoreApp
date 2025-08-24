import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:pos/services/api_config.dart';
import 'package:pos/services/brand_service.dart';
import 'package:pos/services/category_service.dart';
import 'package:uuid/uuid.dart';

var uuid = Uuid();

class PagedProductResponse {
  final List<Product> data;
  final int total;
  final int page;
  final int pageSize;

  PagedProductResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PagedProductResponse.fromJson(Map<String, dynamic> json) {
    return PagedProductResponse(
      data: (json['data'] as List)
          .map((product) => Product.fromJson(product))
          .toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['pageSize'],
    );
  }
}

class CreateProduct {
  String name;
  String localName;
  String brandId;
  String categoryId;
  String notes;
  String? partNo;
  List<ProductAttribute> attributes;

  CreateProduct({
    required this.name,
    required this.localName,
    required this.brandId,
    required this.categoryId,
    required this.notes,
    required this.partNo,
    required this.attributes,
  });

  factory CreateProduct.fromJson(Map<String, dynamic> json) => CreateProduct(
    name: json['name'],
    localName: json['localName'],
    partNo: json['partNo'],
    brandId: json['partNo'],
    categoryId: json['categoryId'],
    notes: json['notes'],
    attributes: (json['attributes'] as List? ?? [])
        .map((v) => ProductAttribute.fromJson(v))
        .toList(),
  );

  Map<String, dynamic> toPostJson() {
    return {
      'name': name,
      'localName': localName,
      'brandId': brandId,
      'categoryId': categoryId,
      'partNo': partNo,
      'notes': notes,
      'attributes': attributes,
    };
  }
}

class Product {
  String id;
  String name;
  String localName;
  String partNo;
  Brand brand;
  Category category;
  String notes;
  List<ProductAttribute> attributes;

  Product({
    required this.id,
    required this.name,
    required this.localName,
    required this.partNo,
    required this.brand,
    required this.category,
    required this.notes,
    required this.attributes,
  });

  factory Product.empty() => Product(
    id: '',
    name: '',
    localName: '',
    partNo: '',
    brand: Brand.empty(),
    category: Category.empty(),
    notes: '',
    attributes: [],
  );

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    localName: json['localName'],
    partNo: json['partNo'],
    brand: Brand.fromJson(json),
    category: Category.fromJson(json),
    notes: json['notes'],
    attributes: (json['attributes'] as List? ?? [])
        .map((v) => ProductAttribute.fromJson(v))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'localName': localName,
    'partNo': partNo,
    'brand': brand,
    'category': category,
    'notes': notes,
    'attributes': attributes.map((v) => v.toJson()).toList(),
  };
}

class ProductAttribute {
  String id;
  String attributeName;
  String attributeValue;

  late TextEditingController nameController;
  late TextEditingController valueController;

  ProductAttribute({
    required this.id,
    required this.attributeName,
    required this.attributeValue,
  }) {
    nameController = TextEditingController(text: attributeName);
    valueController = TextEditingController(text: attributeValue);
  }

  factory ProductAttribute.empty() =>
      ProductAttribute(id: '', attributeName: '', attributeValue: '');

  factory ProductAttribute.fromJson(Map<String, dynamic> json) =>
      ProductAttribute(
        id: json['id'],
        attributeName: json['attributeName'] ?? '',
        attributeValue: json['attributeValue'] ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'attributeName': attributeName,
    'attributeValue': attributeValue,
  };
}

class ProductService {
  final String baseUrl = ApiConfig.product;
  final http.Client client = http.Client();

  Future<PagedProductResponse> fetchtProducts({
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(
      '$baseUrl?search=$search&page=$page&pageSize=$pageSize',
    );
    final response = await client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load Products');
    }
    return PagedProductResponse.fromJson(jsonDecode(response.body));
  }

  Future<Product> createProduct(CreateProduct product) async {
    final response = await client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(product.toPostJson()),
    );
    return Product.fromJson(json.decode(response.body));
  }

  Future<Product> updateProduct(String? id, CreateProduct product) async {
    var response = await client.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(product.toPostJson()),
    );
    return Product.fromJson(json.decode(response.body));
  }

  Future<void> deleteProduct(String id) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.delete(uri);
  }
}
