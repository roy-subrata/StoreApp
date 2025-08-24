import 'package:flutter/material.dart';

class ItemDetailPage extends StatelessWidget {
  final Map<String, dynamic> item;

  const ItemDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> purchaseHistory =
        item['purchaseHistory'] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(item['name'])),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🧾 Item Info
            Text(
              'Local Name: ${item['localName']}',
              style: TextStyle(fontSize: 16),
            ),
            Text('Brand: ${item['brand']}', style: TextStyle(fontSize: 16)),
            Text(
              'Selling Price: ৳${item['price']}',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'Total Quantity: ${item['quantity']} pcs',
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
                            entry['purchasePrice'] < item['price'];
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
