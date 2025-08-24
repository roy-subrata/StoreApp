import 'package:flutter/material.dart';
import 'package:pos/views/sale_form_page.dart';


class SalePage extends StatefulWidget {
  final String title;
  const SalePage({super.key, required this.title});

  @override
  State<SalePage> createState() => _SalePageState();
}

class _SalePageState extends State<SalePage> {
  final List<Map<String, String>> sales = [
    {
      'saleNo': 'PUR-001',
      'saleDate': '2-20-2024',
      'supplier': 'AB',
      'status': 'Draft',
    },
    {
      'saleNo': 'PUR-002',
      'saleDate': '2-20-2024',
      'supplier': 'Company Am',
      'status': 'Draft',
    },
    {
      'saleNo': 'PUR-003',
      'saleDate': '3-01-2024',
      'supplier': 'Tech Supplies',
      'status': 'Completed',
    },
    {
      'saleNo': 'PUR-004',
      'saleDate': '3-05-2024',
      'supplier': 'OfficeMart',
      'status': 'Pending',
    },
    {
      'saleNo': 'Desk Chair',
      'saleDate': '3-10-2024',
      'supplier': 'FurniCo',
      'status': 'Draft',
    },
    {
      'saleNo': 'Coffee Beans',
      'saleDate': '3-12-2024',
      'supplier': 'CafeSupplies',
      'status': 'Completed',
    },
    {
      'saleNo': 'Paper',
      'saleDate': '3-15-2024',
      'supplier': 'PaperWorld',
      'status': 'Pending',
    },
    {
      'saleNo': 'Keyboard',
      'saleDate': '3-18-2024',
      'supplier': 'Tech Supplies',
      'status': 'Draft',
    },
    {
      'saleNo': 'Mouse',
      'saleDate': '3-20-2024',
      'supplier': 'Tech Supplies',
      'status': 'Completed',
    },
    {
      'saleNo': 'Notebook',
      'saleDate': '3-22-2024',
      'supplier': 'StationeryHub',
      'status': 'Pending',
    },
  ];

  final TextEditingController _searchController = TextEditingController();

  String searchText = '';

  List<Map<String, String>> get filteredsales => sales
      .where(
        (p) =>
            p['saleNo']!.toLowerCase().contains(searchText.toLowerCase()) ||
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
                hintText: 'Search sale...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 📋 Product List
            Expanded(
              child: filteredsales.isEmpty
                  ? const Center(child: Text('No sale found.'))
                  : ListView.builder(
                      itemCount: filteredsales.length,
                      itemBuilder: (_, index) {
                        final sale = filteredsales[index];
                        return Card(
                          child: ListTile(
                            title: Text(sale['name'] ?? ''),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('sale No: ${sale['saleNo']}'),
                                Text(
                                  'sale Date: ${sale['saleDate']}',
                                ),
                                Text('Supplier: ${sale['supplier']}'),
                                Text('Status: ${sale['status']}'),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToForm(
                                    sale: sale,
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
        title: const Text('Delete sale'),
        content: const Text('Are you sure you want to delete this sale?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => sales.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToForm({
    Map<String, dynamic>? sale,
    int? index,
  }) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => SaleFormPage()),
    );

    if (result != null) {
      setState(() {
        if (sale != null && index != null) {
          sales[index] = result;
        } else {
          sales.add(result);
        }
      });
    }
  }
}
