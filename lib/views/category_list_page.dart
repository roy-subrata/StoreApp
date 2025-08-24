import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/services/category_service.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newCategoryController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String searchText = '';
  Category _selectCategory = Category(id: '', name: '');
  var isLoading = false;
  List<Category> categories = [];
  bool hasMore = true;
  Timer? _debounce;
  int currentPage = 1;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        _fetchCategories();
      }
    });
  }

  Future<void> _fetchCategories() async {
    setState(() => isLoading = true);

    final response = await CategoryService().fetchCategories(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      categories.addAll(response.data);
      hasMore = categories.length < response.total;
    });
  }

  Future<void> addCategory(String categoryName) async {
    var category = await CategoryService().addCategory(categoryName);
    setState(() {
      categories.add(category);
      _newCategoryController.clear();
    });
  }

  void _saveCategory() async {
    final newCategoryName = _newCategoryController.text.trim();

    if (newCategoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category name cannot be empty.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectCategory.id.isNotEmpty) {
      final updatedCategory = Category(
        id: _selectCategory.id,
        name: newCategoryName,
      );
      try {
        await CategoryService().updateCategory(
          _selectCategory.id,
          updatedCategory,
        );
        setState(() {
          final index = categories.indexWhere(
            (b) => b.id == _selectCategory.id,
          );
          if (index != -1) {
            categories[index] = updatedCategory;
            categories = List.from(categories);
          }
          _selectCategory = Category(id: '', name: '');
          _newCategoryController.clear();
        });
      } catch (e) {
        _showSnackBar('Failed to update category: $e', isError: true);
      }
    } else {
      final exists = categories.any(
        (x) => x.name.toLowerCase() == newCategoryName.toLowerCase(),
      );
      if (!exists) {
        await addCategory(newCategoryName);
        FocusScope.of(context).unfocus();
      } else {
        _showSnackBar('Category already exists.', isError: true);
      }
    }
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
    _newCategoryController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Category List')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔍 Search Input
            TextField(
              controller: _searchController,
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();

                _debounce = Timer(const Duration(milliseconds: 500), () {
                  setState(() {
                    searchText = value;
                    categories.clear();
                    currentPage = 1;
                    hasMore = true;
                  });
                  _fetchCategories();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search category...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 12),

            // ➕ New Category Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newCategoryController,
                    decoration: InputDecoration(
                      hintText: 'Enter new category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(onPressed: _saveCategory, child: Text('Save')),
              ],
            ),
            SizedBox(height: 20),

            // 📃 Category List
            Expanded(
              child: categories.isEmpty && !isLoading
                  ? Center(child: Text('No Category found.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: categories.length + (isLoading ? 1 : 0),
                      itemBuilder: (_, index) {
                        if (index == categories.length) {
                          return Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final category = categories[index];
                        return Card(
                          key: ValueKey(category.id),
                          child: ListTile(
                            leading: Icon(Icons.branding_watermark_rounded),
                            title: Text(category.name),
                            onTap: () =>
                                Navigator.pop<Category>(context, category),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.blue),
                                  tooltip: 'Edit',
                                  onPressed: () =>
                                      _editCategory(context, category),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  tooltip: 'Delete',
                                  onPressed: () =>
                                      _confirmDelete(context, category),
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

  void _editCategory(BuildContext context, Category category) {
    setState(() {
      _newCategoryController.text = category.name;
    });
  }

  void _confirmDelete(BuildContext context, Category category) {
    showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Category'),
          content: Text('Are you sure you want to delete "${category.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                CategoryService().deleteCategory(category.id);
                setState(() {
                  categories.remove(category);
                  _newCategoryController.clear();
                });
                Navigator.pop(context, true);
              },
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
