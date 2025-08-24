import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/services/product_service.dart';
import 'package:pos/views/product_form_page.dart';

class ProductListPage extends StatefulWidget {
  final String title;
  final bool selection;
  const ProductListPage({
    super.key,
    required this.selection,
    required this.title,
  });

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Product> products = [];
  String searchText = '';
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    fetchProducts();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        fetchProducts();
      }
    });
  }

  Future<void> fetchProducts({
    String searchText = '',
    int currentPage = 1,
    int pageSize = 20,
  }) async {
    setState(() => isLoading = true);

    final response = await ProductService().fetchtProducts(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      products.addAll(response.data);
      hasMore = products.length < response.total;
    });
  }

  Future<void> _navigateToForm({Product? product}) async {
    final response = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormPage(existingProduct: product),
      ),
    );

    if (response == null) return; // ✅ User cancelled

    setState(() {
      final index = products.indexWhere((p) => p.id == response.id);
      if (index != -1) {
        products[index] = response; // ✅ Update existing
      } else {
        products.insert(0, response); // ✅ Add new
      }
    });
  }

  void _deleteProduct(int index, Product product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ProductService().deleteProduct(product.id);
              setState(() {
                products.removeAt(index);
              });
              Navigator.pop(context, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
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
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToForm(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // 🔍 Search
            TextField(
              controller: _searchController,
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 500), () {
                  setState(() {
                    searchText = _searchController.text;
                    currentPage = 1;
                    products.clear();
                    fetchProducts();
                  });
                });
              },
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 📋 Product List
            Expanded(
              child: products.isEmpty
                  ? const Center(child: Text('No products found.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: products.length,
                      itemBuilder: (_, index) {
                        final product = products[index];
                        return Card(
                          child: ListTile(
                            title: Text(product.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Local Name: ${product.localName}'),
                                Text('Parts Name: ${product.partNo}'),
                                Text('Brand: ${product.brand.name}'),
                                Text('Category: ${product.category.name}'),
                              ],
                            ),
                            onTap: () {
                              if (widget.selection) {
                                Navigator.pop<Product>(context, product);
                              }
                            },
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToForm(product: product);
                                } else if (value == 'delete') {
                                  _deleteProduct(index, product);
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
