import 'package:flutter/material.dart';

class POSPaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  final String customer;

  const POSPaymentPage({super.key, required this.cart, required this.customer});

  @override
  State<POSPaymentPage> createState() => _POSPaymentPageState();
}

class _POSPaymentPageState extends State<POSPaymentPage> {
  final TextEditingController discountController = TextEditingController();
  String paymentType = 'Cash';

  double get subtotal => widget.cart.fold(
    0.0,
    (sum, item) => sum + (item['price'] * item['quantity']),
  );

  double get discount => double.tryParse(discountController.text) ?? 0.0;
  double get total => (subtotal - discount).clamp(0, double.infinity);

  void completeSale({bool partial = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(partial ? 'Partial Payment Done' : 'Sale Completed'),
      ),
    );
    Navigator.popUntil(context, (route) => route.isFirst); // back to home
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('POS - Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer: ${widget.customer}'),
            const SizedBox(height: 8),
            ...widget.cart.map(
              (item) => Text(
                '${item['name']} - ${item['quantity']} x ${item['price']} = ${item['quantity'] * item['price']}',
              ),
            ),
            const Divider(),

            Text('Subtotal: \$${subtotal.toStringAsFixed(2)}'),

            // Discount
            TextField(
              controller: discountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Discount'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),

            // Payment Type
            DropdownButtonFormField<String>(
              value: paymentType,
              items: [
                'Cash',
                'Card',
                'Bkash',
                'Partial',
              ].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (value) =>
                  setState(() => paymentType = value ?? 'Cash'),
              decoration: const InputDecoration(labelText: 'Payment Type'),
            ),
            const SizedBox(height: 20),

            // Total
            Text(
              'Total: \$${total.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const Spacer(),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () => completeSale(partial: true),
                  child: const Text('Partial Payment'),
                ),
                ElevatedButton(
                  onPressed: completeSale,
                  child: const Text('Complete Sale'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
