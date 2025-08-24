import 'package:flutter/material.dart';
import 'package:pos/services/brand_service.dart';
import 'package:pos/services/category_service.dart';
import 'package:pos/services/supplier_service.dart';
import 'package:pos/services/temp_stock_model.dart';

class TemporaryStockFormPage extends StatefulWidget {
  final TempStock? existingStock; // null = Add mode

  const TemporaryStockFormPage({super.key, this.existingStock});

  @override
  State<TemporaryStockFormPage> createState() => _TemporaryStockFormPageState();
}

class _TemporaryStockFormPageState extends State<TemporaryStockFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TempStockService stockService = TempStockService();

  final _nameController = TextEditingController();
  final _localNameController = TextEditingController();
  final _partNoController = TextEditingController();
  final _noteController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _categoryController = TextEditingController();
  final _brandController = TextEditingController();
  final _supplierControler = TextEditingController();
  final _buyingPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();

  Supplier? selectedSupplier;
  Category? selectedCategory;
  Brand? selectedBrand;

  @override
  void initState() {
    super.initState();
    if (widget.existingStock != null) {
      _nameController.text = widget.existingStock!.name;
      _localNameController.text = widget.existingStock!.localName;
      _partNoController.text = widget.existingStock!.partNo.toString();
      _quantityController.text = widget.existingStock!.quanity.toString();
      _unitController.text = widget.existingStock!.unit;
      _brandController.text = widget.existingStock!.brand.toString();
      _supplierControler.text = widget.existingStock!.supplier.toString();
      _categoryController.text = widget.existingStock!.category.toString();
      _unitController.text = widget.existingStock!.brand.toString();
      _noteController.text = widget.existingStock!.note.toString();
      _buyingPriceController.text = widget.existingStock!.buyPrice.toString();
      _sellingPriceController.text = widget.existingStock!.sellPrice.toString();
      _supplierControler.text = widget.existingStock!.supplier.toString();
      _partNoController.text = widget.existingStock!.partNo.toString();
    }
  }

  Future<void> _saveStock() async {
    if (!_formKey.currentState!.validate()) return;

    final stock = TempStock(
      id:
          widget.existingStock?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      localName: _localNameController.text.trim(),
      buyPrice: double.tryParse(_buyingPriceController.text.trim()) ?? 0.0,
      sellPrice: double.tryParse(_sellingPriceController.text.trim()) ?? 0.0,
      partNo: _partNoController.text.trim(),
      quanity: int.tryParse(_quantityController.text.trim()) ?? 0,
      unit: _unitController.text.trim(),
      supplier: _supplierControler.text.trim(),
      category: _categoryController.text.trim(),
      brand: _brandController.text.trim(),
      note: _noteController.text.trim(),
    );

    if (widget.existingStock == null) {
      stockService.addTemporaryStock(stock);
    } else {
      await stockService.updateTemporaryStock(stock.id, stock);
    }

    Navigator.pop(context,stock); // Return true to indicate list should refresh
  }

  Widget _buildField(
    String label,
    String message,
    TextEditingController controller,
  ) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingStock == null ? "Add Stock" : "Update Stock",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildField("Item", "Enter item name", _nameController),
              _buildField("Local", "Enter local name", _localNameController),
              _buildField("Part No", "Enter part no", _partNoController),
              _buildField("Brand", "Enter brand name", _brandController),
              _buildField(
                "Category",
                "Enter category name",
                _categoryController,
              ),
              _buildField("Quantity", "Enter quantity", _quantityController),
              _buildField("Unit", "Enter unit", _unitController),
              _buildField(
                "Buying Price",
                "Enter buying price",
                _buyingPriceController,
              ),
              _buildField(
                "Selling Price",
                "Enter selling price",
                _sellingPriceController,
              ),
              _buildField(
                "Supplier",
                "Enter supplier name",
                _supplierControler,
              ),
              _buildField("Note", "Enter note", _noteController),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveStock,
                icon: const Icon(Icons.save),
                label: Text(
                  widget.existingStock == null ? "Add Stock" : "Update Stock",
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
