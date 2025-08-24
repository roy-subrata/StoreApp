import 'package:flutter/material.dart';
import 'package:pos/views/pos_payment_page.dart';

class POSOrderPage extends StatefulWidget {
  const POSOrderPage({super.key});

  @override
  State<POSOrderPage> createState() => _POSOrderPageState();
}

class _POSOrderPageState extends State<POSOrderPage> {
  final FocusNode searchFocusNode = FocusNode();

  final List<Map<String, dynamic>> productList = [
    {'name': 'Product A', 'price': 100.0},
    {'name': 'Product B', 'price': 200.0},
    {'name': 'Product C', 'price': 300.0},
  ];

  final List<String> customerList = [
    'Walk-in Customer',
    'Customer A',
    'Customer B',
    'Customer C',
  ];

  String selectedCustomer = 'Walk-in Customer';
  List<Map<String, dynamic>> cart = [];

  void addToCart(Map<String, dynamic> product) {
    setState(() {
      final index = cart.indexWhere((item) => item['name'] == product['name']);
      if (index != -1) {
        cart[index]['quantity'] += 1;
      } else {
        cart.add({
          'name': product['name'],
          'price': product['price'],
          'quantity': 1,
        });
      }
      searchFocusNode.unfocus();
    });
  }

  void proceedToPayment({bool isDraft = false}) {
    if (isDraft) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order saved as draft')),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => POSPaymentPage(cart: cart, customer: selectedCustomer),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('POS - New Sale')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedCustomer,
              items: customerList
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => selectedCustomer = value!),
              decoration: const InputDecoration(
                labelText: 'Select Customer',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Autocomplete<Map<String, dynamic>>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return const Iterable<Map<String, dynamic>>.empty();
                }
                return productList.where((p) =>
                    p['name'].toLowerCase().contains(textEditingValue.text.toLowerCase()));
              },
              displayStringForOption: (option) => option['name'],
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Search Product',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                );
              },
              onSelected: (Map<String, dynamic> selectedProduct) {
                addToCart(selectedProduct);
              },
            ),
            const SizedBox(height: 8),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Cart', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: cart.length,
                itemBuilder: (_, index) {
                  final item = cart[index];
                  return ListTile(
                    title: Text(item['name']),
                    subtitle: Row(
                      children: [
                        const Text('Qty:'),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 50,
                          child: TextFormField(
                            initialValue: item['quantity'].toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              setState(() {
                                item['quantity'] =
                                    int.tryParse(value) ?? item['quantity'];
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text('Price:'),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 70,
                          child: TextFormField(
                            initialValue: item['price'].toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              setState(() {
                                item['price'] =
                                    double.tryParse(value) ?? item['price'];
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() => cart.removeAt(index));
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () => proceedToPayment(isDraft: true),
                  child: const Text('Save as Draft'),
                ),
                ElevatedButton(
                  onPressed: () => proceedToPayment(),
                  child: const Text('Proceed to Payment'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
