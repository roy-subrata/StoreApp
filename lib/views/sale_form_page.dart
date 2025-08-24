import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/services/customer_service.dart';
import 'package:pos/services/product_service.dart';
import 'package:pos/views/customer_list_page.dart';
class SaleFormPage extends StatefulWidget {
  const SaleFormPage({super.key});

  @override
  State<SaleFormPage> createState() => _SaleFormPageState();
}

class _SaleFormPageState extends State<SaleFormPage> {
  TextEditingController customerNameController = TextEditingController(
    text: "Guest",
  );
  TextEditingController phoneController = TextEditingController();
  TextEditingController dateController = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  TextEditingController vatPercentController = TextEditingController(text: "0");
  TextEditingController vatAmountController = TextEditingController(text: "0");
  TextEditingController discountController = TextEditingController(text: "0");
  TextEditingController deliveryChargeController = TextEditingController(
    text: "0",
  );

  double subTotal = 150.0;
  double paidAmount = 0.0;

  List<Product> items = [];

  void handleItemSelected(Product item) {
    setState(() {
      items.add(item);
    });
  }

  Customer? selectedCustomer;
  Future<void> _selectCustomer() async {
    final customer = await Navigator.push<Customer>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CustomerListPage(selection: true, title: 'Select Customer'),
      ),
    );

    if (customer != null) {
      selectedCustomer = customer;
      setState(() {
        customerNameController.text = customer.name;
        phoneController.text = customer.phone;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double vat = double.tryParse(vatAmountController.text) ?? 0;
    double discount = double.tryParse(discountController.text) ?? 0;
    double delivery = double.tryParse(deliveryChargeController.text) ?? 0;
    double total = subTotal + vat + delivery - discount;
    double dueAmount = total - paidAmount;

    return Scaffold(
      appBar: AppBar(title: Text("Add Sale")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildField("INV No.", initialValue: "INV-00001"),
                ),
                SizedBox(width: 8),
                Expanded(child: _buildDateField()),
              ],
            ),
            SizedBox(height: 12),
            _buildField(
              "Customer Name",
              controller: customerNameController,
              onTap: () async => await _selectCustomer(),
            ),
            _buildField("Phone Number", controller: phoneController),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: DropdownButtonFormField<String>(
                value: "ware",
                items: ["ware", "store 2"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {},
                decoration: InputDecoration(
                  labelText: "Warehouse",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            SizedBox(height: 16),

            /// 🔁 Dynamic Item List
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Text("${1} x ${2}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.remove),
                          onPressed: () {
                            setState(() {
                              // if (item['qty'] > 1) item['qty']--;
                            });
                          },
                        ),
                        Text(2.toString()),
                        IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () {
                            setState(() {
                              //item['qty']++;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            /// ➕ Add Item Button
            ElevatedButton(
              onPressed: () async {
                // final newItem = await Navigator.push<Product>(
                //   context,
                //   MaterialPageRoute(
                //     builder: (_) =>
                //       //  ItemPage(onItemSelected: handleItemSelected),
                //   ),
                // );
                // if (newItem != null) {
                //   handleItemSelected(newItem);
                // }
              },
              child: Text("Add Items"),
            ),

            SizedBox(height: 20),
            _buildField(
              "Sub Total",
              initialValue: subTotal.toStringAsFixed(2),
              readOnly: true,
            ),
            Row(
              children: [
                Expanded(
                  child: _buildField("VAT %", controller: vatPercentController),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _buildField("৳", controller: vatAmountController),
                ),
              ],
            ),
            _buildField("Discount", controller: discountController),
            _buildField(
              "Delivery Charge",
              controller: deliveryChargeController,
            ),
            _buildField(
              "Total",
              initialValue: total.toStringAsFixed(2),
              readOnly: true,
            ),
            _buildField(
              "Paid Amount",
              onChanged: (val) {
                setState(() {
                  paidAmount = double.tryParse(val) ?? 0;
                });
              },
            ),
            _buildField("Return Amount", initialValue: "0.00", readOnly: true),
            _buildField(
              "Due Amount",
              initialValue: dueAmount.toStringAsFixed(2),
              readOnly: true,
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: DropdownButtonFormField<String>(
                value: "Cash",
                items: ["Cash", "Card", "bKash"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {},
                decoration: InputDecoration(
                  labelText: "Payment Type",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: Text("Cancel"),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(onPressed: () {}, child: Text("Save")),
                ),
              ],
            ),

            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.print),
              label: Text("Kitchen Copy"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label, {
    TextEditingController? controller,
    String? initialValue,
    bool readOnly = false,
    void Function()? onTap,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        controller: controller,
        initialValue: controller == null ? initialValue : null,
        readOnly: readOnly,
        onChanged: onChanged,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        controller: dateController,
        readOnly: true,
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
          );
          if (picked != null) {
            dateController.text = DateFormat('yyyy-MM-dd').format(picked);
          }
        },
        decoration: InputDecoration(
          labelText: "Date",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
