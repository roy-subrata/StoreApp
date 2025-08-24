import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/services/supplier_service.dart';
import 'package:pos/views/Supplier_form_page.dart';


class SupplierListPage extends StatefulWidget {
  final String title;
  final bool selection;
  const SupplierListPage({
    super.key,
    required this.selection,
    required this.title,
  });

  @override
  State<SupplierListPage> createState() => _SupplierListPageState();
}

class _SupplierListPageState extends State<SupplierListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Supplier> suppliers = [];
  String searchText = '';
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    fetchSuppliers();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        fetchSuppliers();
      }
    });
  }

  Future<void> fetchSuppliers() async {
    setState(() => isLoading = true);

    final response = await SupplierService().fetchSuppliers(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      suppliers.addAll(response.data);
      hasMore = suppliers.length < response.total;
    });
  }

  void _confirmDelete(BuildContext context, Supplier Supplier) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Supplier'),
        content: Text('Are you sure you want to delete "${Supplier.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              SupplierService().deleteSupplier(Supplier.id);
              setState(() {
                suppliers.remove(Supplier);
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

  Future<void> _navigateToEditSupplier(Supplier supplier) async {
    final result = await Navigator.push<Supplier>(
      context,
      MaterialPageRoute(builder: (_) => SupplierFormPage(supplier: supplier)),
    );

    if (result != null) {
      final index = suppliers.indexWhere((c) => c.id == result.id);
      if (index != -1) {
        setState(() {
          suppliers[index] = result; // Update existing Supplier
        });
      }
    }
  }

  Future<void> _navigateToAddSupplier() async {
    final result = await Navigator.push<Supplier>(
      context,
      MaterialPageRoute(builder: (_) => SupplierFormPage()),
    );

    if (result != null) {
      setState(() {
        suppliers.insert(0, result); // Add new Supplier at top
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
            onPressed: _navigateToAddSupplier,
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
                    suppliers.clear();
                    fetchSuppliers();
                  });
                });
              },
              decoration: InputDecoration(
                labelText: 'Search Suppliers',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: suppliers.isEmpty && !isLoading
                  ? Center(child: Text('No Suppliers found.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: suppliers.length,
                      itemBuilder: (_, index) {
                        final supplier = suppliers[index];
                        return Card(
                          child: ListTile(
                            title: Text(supplier.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Name: ${supplier.name}'),
                                Text('Phone: ${supplier.phone}'),
                                Text('Email: ${supplier.email}'),
                                Text('Address: ${supplier.address}'),
                              ],
                            ),
                            onTap: () {
                              if (widget.selection) {
                                Navigator.pop<Supplier>(context, supplier);
                              }
                            },
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToEditSupplier(supplier);
                                } else if (value == 'delete') {
                                  _confirmDelete(context, supplier);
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
