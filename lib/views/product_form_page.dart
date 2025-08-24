import 'package:flutter/material.dart';
import 'package:pos/services/brand_service.dart';
import 'package:pos/services/category_service.dart';
import 'package:pos/services/product_service.dart';
import 'package:pos/views/brand_list_page.dart';
import 'package:pos/views/category_list_page.dart';

class ProductFormPage extends StatefulWidget {
  final Product? existingProduct;

  const ProductFormPage({super.key, this.existingProduct});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _localNameController = TextEditingController();
  final _brandController = TextEditingController();
  final _categoryController = TextEditingController();
  final _partNoController = TextEditingController();
  final _notesController = TextEditingController();

  Category _selectedCategory = Category.empty();
  Brand _selectedBrand = Brand.empty();

  final List<ProductAttribute> attributes = [];

  @override
  void initState() {
    super.initState();
    final product = widget.existingProduct;
    if (product != null) {
      _nameController.text = product.name;
      _localNameController.text = product.localName;
      _brandController.text = product.brand.name;
      _categoryController.text = product.category.name;
      _notesController.text = product.notes;
      _partNoController.text = product.partNo;
      _selectedCategory = product.category;
      _selectedBrand = product.brand;
      if (product.attributes.isNotEmpty) {
        setState(() {
          attributes.addAll(
            product.attributes.map(
              (x) => ProductAttribute(
                id: x.id,
                attributeName: x.attributeName,
                attributeValue: x.attributeValue,
              ),
            ),
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _localNameController.dispose();
    _brandController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    _partNoController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    //    setState(() => isLoading = true);

    final request = CreateProduct(
      name: _nameController.text.trim(),
      localName: _localNameController.text.trim(),
      brandId: _selectedBrand.id,
      categoryId: _selectedCategory.id,
      notes: _notesController.text.trim(),
      partNo: _partNoController.text.trim(),
      attributes: attributes
          .where(
            (a) =>
                a.attributeName.trim().isNotEmpty ||
                a.attributeValue.trim().isNotEmpty,
          )
          .toList(), // filter empty variations
    );

    try {
      Product product;
      if (widget.existingProduct != null) {
        product = await ProductService().updateProduct(
          widget.existingProduct!.id,
          request,
        );
      } else {
        product = await ProductService().createProduct(request);
      }

      // ✅ Check if widget is still mounted before using context
      if (!mounted) return;

      Navigator.pop(context, product);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      //if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      ),
    );
  }

  Future<void> _selectCategory() async {
    final selectedCategory = await Navigator.push<Category>(
      context,
      MaterialPageRoute(builder: (context) => CategoryListPage()),
    );

    if (selectedCategory != null) {
      _selectedCategory = selectedCategory;
      setState(() {
        _categoryController.text = selectedCategory.name;
      });
    }
  }

  Future<void> _selectBrand() async {
    final selectedBrand = await Navigator.push<Brand>(
      context,
      MaterialPageRoute(builder: (context) => BrandListPage()),
    );

    if (selectedBrand != null) {
      _selectedBrand = selectedBrand;
      setState(() {
        _brandController.text = selectedBrand.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingProduct != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Product' : 'Add Product')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildField('Product Name', _nameController),
              _buildField('Local Name', _localNameController),
              _buildField('Part No', _partNoController),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextFormField(
                  controller: _categoryController,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onTap: _selectCategory,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextFormField(
                  controller: _brandController,
                  decoration: InputDecoration(
                    labelText: 'Brand',
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onTap: _selectBrand,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildField('Notes', _notesController),
              const SizedBox(height: 16),
              _buildVariationsSection(),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: Text(isEdit ? 'Update' : 'Add'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVariationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Variations", style: TextStyle(fontWeight: FontWeight.bold)),
        ...attributes.asMap().entries.map((entry) {
          final index = entry.key;
          final variation = entry.value;
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: variation.attributeName,
                          decoration: InputDecoration(
                            labelText: "Name",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (v) => variation.attributeName = v,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: variation.attributeValue,
                          decoration: InputDecoration(
                            labelText: "Value",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (v) => variation.attributeValue = v,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() => attributes.removeAt(index));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () {
                setState(() {
                  attributes.add(
                    ProductAttribute(
                      id: '',
                      attributeName: '',
                      attributeValue: '',
                    ),
                  );
                });
              },
              icon: Icon(Icons.add),
              label: Text("Add Variation"),
            ),
          ],
        ),
      ],
    );
  }
}
