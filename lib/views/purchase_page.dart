import 'package:flutter/material.dart';
import 'package:pos/views/purchase_form_page.dart';

class PurchasePage extends StatefulWidget {
  final String title;
  const PurchasePage({super.key, required this.title});

  @override
  State<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends State<PurchasePage> {
  final List<Map<String, String>> purchases = [
    {
      'purchaseNo': 'PUR-001',
      'purchaseDate': '2-20-2024',
      'supplier': 'AB',
      'status': 'Draft',
    },
  ];

  final TextEditingController _searchController = TextEditingController();

  String searchText = '';

  List<Map<String, String>> get filteredpurchases => purchases
      .where(
        (p) =>
            p['purchaseNo']!.toLowerCase().contains(searchText.toLowerCase()) ||
            p['date']!.toLowerCase().contains(searchText.toLowerCase()) ||
            p['supplier']!.toLowerCase().contains(searchText.toLowerCase()),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToForm(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // 🔍 Search
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => searchText = value),
              decoration: InputDecoration(
                hintText: 'Search purchase...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 📋 Product List
            Expanded(
              child: filteredpurchases.isEmpty
                  ? const Center(child: Text('No purchase found.'))
                  : ListView.builder(
                      itemCount: filteredpurchases.length,
                      itemBuilder: (_, index) {
                        final purchase = filteredpurchases[index];
                        return Card(
                          child: ListTile(
                            title: Text(purchase['name'] ?? ''),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Purchase No: ${purchase['purchaseNo']}'),
                                Text(
                                  'Purchase Date: ${purchase['purchaseDate']}',
                                ),
                                Text('Supplier: ${purchase['supplier']}'),
                                Text('Status: ${purchase['status']}'),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToForm(
                                    purchase: purchase,
                                    index: index,
                                  );
                                } else if (value == 'delete') {
                                  _deletePuchase(index);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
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

  void _deletePuchase(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Purchase'),
        content: const Text('Are you sure you want to delete this purchase?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => purchases.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToForm({
    Map<String, dynamic>? purchase,
    int? index,
  }) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => PurchaseFormPage()),
    );

    if (result != null) {
      setState(() {
        if (purchase != null && index != null) {
          purchases[index] = result;
        } else {
          purchases.add(result);
        }
      });
    }
  }
}
