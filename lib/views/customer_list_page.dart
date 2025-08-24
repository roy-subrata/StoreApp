import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/services/customer_service.dart';
import 'package:pos/views/customer_form_page.dart';

class CustomerListPage extends StatefulWidget {
  final String title;
  final bool selection;
  const CustomerListPage({
    super.key,
    required this.selection,
    required this.title,
  });

  @override
  State<CustomerListPage> createState() => _CustomerListPageState();
}

class _CustomerListPageState extends State<CustomerListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Customer> customers = [];
  String searchText = '';
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        fetchCustomers();
      }
    });
  }

  Future<void> fetchCustomers() async {
    setState(() => isLoading = true);

    final response = await CustomerService().fetchCustomers(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      customers.addAll(response.data);
      hasMore = customers.length < response.total;
    });
  }

  void _confirmDelete(BuildContext context, Customer customer) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Customer'),
        content: Text('Are you sure you want to delete "${customer.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              CustomerService().deleteCustomer(customer.id);
              setState(() {
                customers.remove(customer);
                _searchController.clear();
              });
              Navigator.pop(context, true);
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToEditCustomer(Customer customer) async {
    final result = await Navigator.push<Customer>(
      context,
      MaterialPageRoute(builder: (_) => CustomerFormPage(customer: customer)),
    );

    if (result != null) {
      final index = customers.indexWhere((c) => c.id == result.id);
      if (index != -1) {
        setState(() {
          customers[index] = result; // Update existing customer
        });
      }
    }
  }

  Future<void> _navigateToAddCustomer() async {
    final result = await Navigator.push<Customer>(
      context,
      MaterialPageRoute(builder: (_) => CustomerFormPage()),
    );

    if (result != null) {
      setState(() {
        customers.insert(0, result); // Add new customer at top
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddCustomer,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 500), () {
                  setState(() {
                    searchText = _searchController.text;
                    currentPage = 1;
                    customers.clear();
                    fetchCustomers();
                  });
                });
              },
              decoration: InputDecoration(
                labelText: 'Search Customers',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: customers.isEmpty && !isLoading
                  ? Center(child: Text('No customers found.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: customers.length,
                      itemBuilder: (_, index) {
                        final customer = customers[index];
                        return Card(
                          child: ListTile(
                            title: Text(customer.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Name: ${customer.name}'),
                                Text('Phone: ${customer.phone}'),
                                Text('Email: ${customer.email}'),
                                Text('Address: ${customer.address}'),
                              ],
                            ),
                            onTap: () {
                              if (widget.selection) {
                                Navigator.pop<Customer>(context, customer);
                              }
                            },
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToEditCustomer(customer);
                                } else if (value == 'delete') {
                                  _confirmDelete(context, customer);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
