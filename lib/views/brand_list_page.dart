import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/services/brand_service.dart';

class BrandListPage extends StatefulWidget {
  const BrandListPage({super.key});

  @override
  State<BrandListPage> createState() => _BrandListPageState();
}

class _BrandListPageState extends State<BrandListPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newBrandController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String searchText = '';
  Brand _selectBrand = Brand(id: '', name: '');
  List<Brand> brands = [];
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchBrands();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        _fetchBrands();
      }
    });
  }

  Future<void> _fetchBrands() async {
    setState(() => isLoading = true);

    final response = await BrandService().fetchBrands(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      brands.addAll(response.data);
      hasMore = brands.length < response.total;
    });
  }

  Future<void> _addBrand(String brandName) async {
    final newBrand = await BrandService().addBrand(brandName);
    setState(() {
      brands.add(newBrand);
      _newBrandController.clear();
    });
  }

  void _saveBrand() async {
    final newBrandName = _newBrandController.text.trim();

    if (newBrandName.isEmpty) {
      _showSnackBar('Brand name cannot be empty.', isError: true);
      return;
    }

    if (_selectBrand.id.isNotEmpty) {
      final updatedBrand = Brand(id: _selectBrand.id, name: newBrandName);
      try {
        await BrandService().updateBrand(_selectBrand.id, updatedBrand);
        setState(() {
          final index = brands.indexWhere((b) => b.id == _selectBrand.id);
          if (index != -1) {
            brands[index] = updatedBrand;
            brands = List.from(brands);
          }
          _selectBrand = Brand(id: '', name: '');
          _newBrandController.clear();
        });
      } catch (e) {
        _showSnackBar('Failed to update brand: $e', isError: true);
      }
    } else {
      final exists = brands.any(
        (x) => x.name.toLowerCase() == newBrandName.toLowerCase(),
      );
      if (!exists) {
        await _addBrand(newBrandName);
        FocusScope.of(context).unfocus();
      } else {
        _showSnackBar('Brand already exists.', isError: true);
      }
    }
  }

  void _editBrand(BuildContext context, Brand brand) {
    setState(() {
      _selectBrand = brand;
      _newBrandController.text = brand.name;
    });
  }

  void _confirmDelete(BuildContext context, Brand brand) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Brand'),
        content: Text('Are you sure you want to delete "${brand.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              BrandService().deleteBrand(brand.id);
              setState(() {
                brands.remove(brand);
                _newBrandController.clear();
              });
              Navigator.pop(context, true);
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _newBrandController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Brand List')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();

                _debounce = Timer(const Duration(milliseconds: 500), () {
                  setState(() {
                    searchText = value;
                    brands.clear();
                    currentPage = 1;
                    hasMore = true;
                  });
                  _fetchBrands();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search Brand...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newBrandController,
                    decoration: InputDecoration(
                      hintText: 'Enter new Brand',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(onPressed: _saveBrand, child: Text('Save')),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: brands.isEmpty && !isLoading
                  ? Center(child: Text('No brand found.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: brands.length + (isLoading ? 1 : 0),
                      itemBuilder: (_, index) {
                        if (index == brands.length) {
                          return Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final brand = brands[index];
                        return Card(
                          key: ValueKey(brand.id),
                          child: ListTile(
                            leading: Icon(Icons.branding_watermark_rounded),
                            title: Text(brand.name),
                            onTap: () => Navigator.pop<Brand>(context, brand),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.blue),
                                  tooltip: 'Edit',
                                  onPressed: () => _editBrand(context, brand),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  tooltip: 'Delete',
                                  onPressed: () =>
                                      _confirmDelete(context, brand),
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
