import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pos/services/api_config.dart';

class PagedCustomerResponse {
  final List<Customer> data;
  final int total;
  final int page;
  final int pageSize;

  PagedCustomerResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PagedCustomerResponse.fromJson(Map<String, dynamic> json) {
    return PagedCustomerResponse(
      data: (json['data'] as List)
          .map((item) => Customer.fromJson(item))
          .toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['pageSize'],
    );
  }
}

class Customer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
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

class CustomerService {
  final String baseUrl =  ApiConfig.customer;
  final http.Client client = http.Client();

  Future<PagedCustomerResponse> fetchCustomers({
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await client.get(
      Uri.parse('$baseUrl?search=$search&page=$page&pageSize=$pageSize'),
    );
    return PagedCustomerResponse.fromJson(json.decode(response.body));
  }

  Future<Customer> createCustomer(Customer customer) async {
    final response = await client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(customer.toPostJson()),
    );
    return Customer.fromJson(json.decode(response.body));
  }

  Future<Customer> updateCustomer(Customer customer) async {
    final response = await client.put(
      Uri.parse('$baseUrl/${customer.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(customer.toPutJson()),
    );

    return Customer.fromJson(json.decode(response.body));
  }

  Future<void> deleteCustomer(String id) async {
    final uri = Uri.parse('$baseUrl/$id');
    await client.delete(uri);
  }
}
