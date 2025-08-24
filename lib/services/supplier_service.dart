import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pos/services/api_config.dart';

class PagedSupplierResponse {
  final List<Supplier> data;
  final int total;
  final int page;
  final int pageSize;

  PagedSupplierResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PagedSupplierResponse.fromJson(Map<String, dynamic> json) {
    return PagedSupplierResponse(
      data: (json['data'] as List)
          .map((item) => Supplier.fromJson(item))
          .toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['pageSize'],
    );
  }
}

class Supplier {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;

  Supplier({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

 factory Supplier.empty() => Supplier(
    id: '',
    name: '',
    email: '',
    phone: '',
    address: ''
  );

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toPostJson() {
    return {'name': name, 'email': email, 'phone': phone, 'address': address};
  }

  Map<String, dynamic> toPutJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }
}

class SupplierService {
  final String baseUrl =  ApiConfig.supplier;
  final http.Client client = http.Client();

  Future<PagedSupplierResponse> fetchSuppliers({
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await client.get(
      Uri.parse('$baseUrl?search=$search&page=$page&pageSize=$pageSize'),
    );
    return PagedSupplierResponse.fromJson(json.decode(response.body));
  }

  Future<Supplier> createSupplier(Supplier supplier) async {
    final response = await client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(supplier.toPostJson()),
    );
    return Supplier.fromJson(json.decode(response.body));
  }

  Future<Supplier> updateSupplier(Supplier supplier) async {
    final response = await client.put(
      Uri.parse('$baseUrl/${supplier.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(supplier.toPutJson()),
    );

    return Supplier.fromJson(json.decode(response.body));
  }

  Future<void> deleteSupplier(String id) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.delete(uri);
  }
}
