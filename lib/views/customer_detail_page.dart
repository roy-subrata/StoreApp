
import 'package:flutter/material.dart';

class CustomerDetailPage extends StatelessWidget {
  final Map<String, dynamic> customer;

  const CustomerDetailPage({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> purchaseHistory =
        customer['purchaseHistory'] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(customer['name'])),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🧾 customer Info
            Text('Name: ${customer['name']}', style: TextStyle(fontSize: 16)),
            Text('Email: ${customer['email']}', style: TextStyle(fontSize: 16)),
            Text('Phone: ${customer['phone']}', style: TextStyle(fontSize: 16)),
            Text(
              'Address: ${customer['address']}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),

            Text(
              'Purchase History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            Expanded(
              child: purchaseHistory.isEmpty
                  ? Text('No purchase history available.')
                  : ListView.builder(
                      itemCount: purchaseHistory.length,
                      itemBuilder: (_, index) {
                        final entry = purchaseHistory[index];
                        final isCheaper =
                            entry['purchasePrice'] < customer['price'];
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: Icon(Icons.history),
                            title: Text('Supplier: ${entry['supplier']}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Date: ${entry['date']}'),
                                Text('Quantity: ${entry['quantity']} pcs'),
                                Text(
                                  'Purchase Price: ৳${entry['purchasePrice']}',
                                ),
                              ],
                            ),
                            trailing: Icon(
                              isCheaper
                                  ? Icons.trending_down
                                  : Icons.trending_up,
                              color: isCheaper ? Colors.green : Colors.red,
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
