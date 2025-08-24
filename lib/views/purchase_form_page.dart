// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:pos/services/product_service.dart';
// import 'package:pos/services/supplier_service.dart';
// import 'package:pos/views/product_list_page.dart';
// import 'package:pos/views/supplier_list_page.dart';

// class PurchaseFormPage extends StatefulWidget {
//   const PurchaseFormPage({super.key});

//   @override
//   State<PurchaseFormPage> createState() => _PurchaseFormPageState();
// }

// class _PurchaseFormPageState extends State<PurchaseFormPage> {
//   TextEditingController supplierNameController = TextEditingController(
//     text: "",
//   );
//   TextEditingController phoneController = TextEditingController();
//   TextEditingController dateController = TextEditingController(
//     text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
//   );
//   TextEditingController vatPercentController = TextEditingController(text: "0");
//   TextEditingController vatAmountController = TextEditingController(text: "0");
//   TextEditingController discountController = TextEditingController(text: "0");
//   TextEditingController deliveryChargeController = TextEditingController(
//     text: "0",
//   );

//   double subTotal = 0.0;
//   double paidAmount = 0.0;

//   Supplier? selectedSupplier;
//   List<PurchaseItem> items = [];

//   Future<void> _selectSupplier() async {
//     final supplier = await Navigator.push<Supplier>(
//       context,
//       MaterialPageRoute(
//         builder: (context) =>
//             SupplierListPage(selection: true, title: 'Select Supplier'),
//       ),
//     );

//     if (supplier != null) {
//       selectedSupplier = supplier;
//       setState(() {
//         supplierNameController.text = supplier.name;
//         phoneController.text = supplier.phone;
//       });
//     }
//   }

//   Future<void> _selectStock() async {
//     final product = await Navigator.push<Product>(
//       context,
//       MaterialPageRoute(
//         builder: (context) =>
//             ProductListPage(selection: true, title: 'Select Stock'),
//       ),
//     );

//     if (product != null) {
//       setState(() {
//         final index = items.indexWhere((i) => i.product.id == product.id);
//         if (index != -1) {
//           items[index].qty++;
//         } else {
//           items.add(PurchaseItem(product: product, qty: 1, price: 0));
//         }
//         _recalculateTotals();
//       });
//     }
//   }

//   void _recalculateTotals() {
//     subTotal = items.fold(0, (sum, item) => sum + item.subtotal);

//     double vat = double.tryParse(vatAmountController.text) ?? 0;
//     double discount = double.tryParse(discountController.text) ?? 0;
//     double delivery = double.tryParse(deliveryChargeController.text) ?? 0;

//     double total = subTotal + vat + delivery - discount;
//     double due = total - paidAmount;

//     setState(() {
//       // update controllers or just use variables
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     double vat = double.tryParse(vatAmountController.text) ?? 0;
//     double discount = double.tryParse(discountController.text) ?? 0;
//     double delivery = double.tryParse(deliveryChargeController.text) ?? 0;
//     double total = subTotal + vat + delivery - discount;
//     double dueAmount = total - paidAmount;

//     return Scaffold(
//       appBar: AppBar(title: Text("Add Purchase")),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(child: _buildField("PR No.", initialValue: "P-00001")),
//                 SizedBox(width: 8),
//                 Expanded(child: _buildDateField()),
//               ],
//             ),
//             SizedBox(height: 12),
//             _buildField(
//               "Supplier Name",
//               controller: supplierNameController,
//               onTap: () async => await _selectSupplier(),
//             ),
//             _buildField("Phone Number", controller: phoneController),

//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: DropdownButtonFormField<String>(
//                 value: "ware",
//                 items: ["ware", "store 2"]
//                     .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                     .toList(),
//                 onChanged: (val) {},
//                 decoration: InputDecoration(
//                   labelText: "Warehouse",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ),

//             SizedBox(height: 16),

//             /// 🔁 Dynamic Item List
//             ListView.builder(
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               itemCount: items.length,
//               itemBuilder: (context, index) {
//                 PurchaseItem item = items[index];
//                 return Card(
//                   margin: EdgeInsets.symmetric(vertical: 4),
//                   child: Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Main Row: Name, Quantity, Price
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             // Item Name
//                             Expanded(
//                               flex: 3,
//                               child: Text(
//                                 item.product.localName,
//                                 style: TextStyle(fontWeight: FontWeight.bold),
//                               ),
//                             ),
//                             // Quantity Input with +/- buttons
//                             Expanded(
//                               flex: 3,
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   IconButton(
//                                     icon: Icon(Icons.remove),
//                                     onPressed: () {
//                                       if (item.qty > 1) {
//                                         setState(() {
//                                           item.qty--;
//                                           _recalculateTotals();
//                                         });
//                                       }
//                                     },
//                                   ),
//                                   Text(item.qty.toString()),
//                                   IconButton(
//                                     icon: Icon(Icons.add),
//                                     onPressed: () {
//                                       setState(() {
//                                         item.qty++;
//                                         _recalculateTotals();
//                                       });
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             // Price Input
//                             Expanded(
//                               flex: 3,
//                               child: TextField(
//                                 keyboardType: TextInputType.numberWithOptions(
//                                   decimal: true,
//                                 ),
//                                 decoration: InputDecoration(
//                                   labelText: 'Price',
//                                   isDense: true,
//                                   border: OutlineInputBorder(),
//                                 ),
//                                 onChanged: (value) {
//                                   setState(() {
//                                     item.price = double.tryParse(value) ?? 0;
//                                     _recalculateTotals();
//                                   });
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                         // SizedBox(height: 8),
//                         // // Mini detail below
//                         // Text(
//                         //   "Subtotal: ${stock.qty} x ${stock.price?.toStringAsFixed(2) ?? '0.00'} = ${(stock.qty * (stock.price ?? 0)).toStringAsFixed(2)}",
//                         //   style: TextStyle(
//                         //     fontSize: 12,
//                         //     color: Colors.grey[700],
//                         //   ),
//                         // ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 await _selectStock();
//               },
//               child: Text("Add Items"),
//             ),

//             SizedBox(height: 20),
//             _buildField(
//               "Sub Total",
//               initialValue: subTotal.toStringAsFixed(2),
//               readOnly: true,
//             ),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildField("VAT %", controller: vatPercentController),
//                 ),
//                 SizedBox(width: 8),
//                 Expanded(
//                   child: _buildField("৳", controller: vatAmountController),
//                 ),
//               ],
//             ),
//             _buildField(
//               "Discount",
//               controller: discountController,
//               onChanged: (val) => _recalculateTotals(),
//             ),
//             _buildField(
//               "Delivery Charge",
//               controller: deliveryChargeController,
//               onChanged: (val) => _recalculateTotals(),
//             ),
//             _buildField(
//               "Total",
//               initialValue: total.toStringAsFixed(2),
//               readOnly: true,
//             ),
//             _buildField(
//               "Paid Amount",
//               onChanged: (val) {
//                 setState(() {
//                   paidAmount = double.tryParse(val) ?? 0;
//                 });
//               },
//             ),
//             _buildField("Return Amount", initialValue: "0.00", readOnly: true),
//             _buildField(
//               "Due Amount",
//               initialValue: dueAmount.toStringAsFixed(2),
//               readOnly: true,
//             ),

//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: DropdownButtonFormField<String>(
//                 value: "Cash",
//                 items: ["Cash", "Card", "bKash"]
//                     .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                     .toList(),
//                 onChanged: (val) {},
//                 decoration: InputDecoration(
//                   labelText: "Payment Type",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ),

//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: () {},
//                     child: Text("Cancel"),
//                   ),
//                 ),
//                 SizedBox(width: 8),
//                 Expanded(
//                   child: ElevatedButton(onPressed: () {}, child: Text("Save")),
//                 ),
//               ],
//             ),

//             SizedBox(height: 10),
//             ElevatedButton.icon(
//               onPressed: () {},
//               icon: Icon(Icons.print),
//               label: Text("Kitchen Copy"),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildField(
//     String label, {
//     TextEditingController? controller,
//     String? initialValue,
//     bool readOnly = false,
//     void Function()? onTap,
//     Function(String)? onChanged,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: TextFormField(
//         controller: controller,
//         initialValue: controller == null ? initialValue : null,
//         readOnly: readOnly,
//         onChanged: onChanged,
//         onTap: onTap,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       ),
//     );
//   }

//   Widget _buildDateField() {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: TextFormField(
//         controller: dateController,
//         readOnly: true,
//         onTap: () async {
//           DateTime? picked = await showDatePicker(
//             context: context,
//             initialDate: DateTime.now(),
//             firstDate: DateTime(2020),
//             lastDate: DateTime(2030),
//           );
//           if (picked != null) {
//             dateController.text = DateFormat('yyyy-MM-dd').format(picked);
//           }
//         },
//         decoration: InputDecoration(
//           labelText: "Date",
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       ),
//     );
//   }
// }

// class PurchaseItem {
//   final Product product;
//   int qty;
//   double price;

//   PurchaseItem({required this.product, this.qty = 1, this.price = 0.0});

//   double get subtotal => qty * price;
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/services/product_service.dart';
import 'package:pos/services/supplier_service.dart';
import 'package:pos/views/product_list_page.dart';
import 'package:pos/views/supplier_list_page.dart';

class PurchaseFormPage extends StatefulWidget {
  const PurchaseFormPage({super.key});

  @override
  State<PurchaseFormPage> createState() => _PurchaseFormPageState();
}

class _PurchaseFormPageState extends State<PurchaseFormPage> {
  TextEditingController supplierNameController = TextEditingController();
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

  double subTotal = 0.0;
  double paidAmount = 0.0;
  double total = 0.0;
  double dueAmount = 0.0;

  Supplier? selectedSupplier;
  List<PurchaseItem> items = [];

  Future<void> _selectSupplier() async {
    final supplier = await Navigator.push<Supplier>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SupplierListPage(selection: true, title: 'Select Supplier'),
      ),
    );

    if (supplier != null) {
      selectedSupplier = supplier;
      setState(() {
        supplierNameController.text = supplier.name;
        phoneController.text = supplier.phone;
      });
    }
  }

  Future<void> _selectStock() async {
    final product = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductListPage(selection: true, title: 'Select Product'),
      ),
    );

    if (product != null) {
      setState(() {
        final index = items.indexWhere((i) => i.product.id == product.id);
        if (index != -1) {
          items[index].qty++;
        } else {
          items.add(PurchaseItem(product: product, qty: 1, price: 0));
        }
        _recalculateTotals();
      });
    }
  }

  void _recalculateTotals() {
    subTotal = items.fold(0, (sum, item) => sum + item.subtotal);

    double vatPercent = double.tryParse(vatPercentController.text) ?? 0;
    double vat = (subTotal * vatPercent) / 100;

    double discount = double.tryParse(discountController.text) ?? 0;
    double delivery = double.tryParse(deliveryChargeController.text) ?? 0;

    total = subTotal + vat + delivery - discount;
    dueAmount = total - paidAmount;

    vatAmountController.text = vat.toStringAsFixed(2);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Purchase")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildField("PR No.", initialValue: "P-00001")),
                SizedBox(width: 8),
                Expanded(child: _buildDateField()),
              ],
            ),
            _buildField(
              "Supplier Name",
              controller: supplierNameController,
              onTap: () async => await _selectSupplier(),
            ),
            _buildField("Phone Number", controller: phoneController),

            SizedBox(height: 16),

            /// 🔁 Dynamic Item List
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                PurchaseItem item = items[index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        // Item Name
                        Expanded(
                          flex: 3,
                          child: Text(
                            item.product.localName,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        // Quantity Input with +/- buttons
                        Expanded(
                          flex: 3,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: Icon(Icons.remove),
                                onPressed: () {
                                  if (item.qty > 1) {
                                    setState(() {
                                      item.qty--;
                                      _recalculateTotals();
                                    });
                                  }
                                },
                              ),
                              Text(item.qty.toString()),
                              IconButton(
                                icon: Icon(Icons.add),
                                onPressed: () {
                                  setState(() {
                                    item.qty++;
                                    _recalculateTotals();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        // Price Input
                        Expanded(
                          flex: 3,
                          child: TextField(
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Price',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                item.price = double.tryParse(value) ?? 0;
                                _recalculateTotals();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ElevatedButton(
              onPressed: () async {
                await _selectStock();
              },
              child: Text("Add Items"),
            ),

            SizedBox(height: 20),
            _buildField(
              "Sub Total",
              initialValue: subTotal.toStringAsFixed(2),
              readOnly: true,
              onChanged: (val) => _recalculateTotals(),
            ),
            // Row(
            //   children: [
            //     Expanded(
            //       child: _buildField(
            //         "VAT %",
            //         controller: vatPercentController,
            //         onChanged: (val) => _recalculateTotals(),
            //       ),
            //     ),
            //     SizedBox(width: 8),
            //     Expanded(
            //       child: _buildField(
            //         "VAT ৳",
            //         controller: vatAmountController,
            //         readOnly: true,
            //         onChanged: (val) => _recalculateTotals(),
            //       ),
            //     ),
            //   ],
            // ),
            // _buildField(
            //   "Discount",
            //   controller: discountController,
            //   onChanged: (val) => _recalculateTotals(),
            // ),
            _buildField(
              "Delivery Charge",
              controller: deliveryChargeController,
              onChanged: (val) => _recalculateTotals(),
            ),
            _buildField(
              "Total",
              initialValue: total.toStringAsFixed(2),
              readOnly: true,
              onChanged: (val) => _recalculateTotals(),
            ),
            _buildField(
              "Paid Amount",
              onChanged: (val) {
                setState(() {
                  paidAmount = double.tryParse(val) ?? 0;
                  _recalculateTotals();
                });
              },
            ),
            _buildField(
              "Due Amount",
              initialValue: dueAmount.toStringAsFixed(2),
              readOnly: true,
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

class PurchaseItem {
  final Product product;
  int qty;
  double price;

  PurchaseItem({required this.product, this.qty = 1, this.price = 0.0});

  double get subtotal => qty * price;
}
