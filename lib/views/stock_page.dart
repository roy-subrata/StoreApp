import 'package:flutter/material.dart';
import 'package:pos/views/item_detail_page.dart';


class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  List<String> categories = [
    'All',
    'Electronics',
    'Grocery',
    'Clothes',
    'Books',
  ];
  String selectedCategory = 'All';
  String searchText = '';

  List<Map<String, dynamic>> allProducts = [
    {
      'name': 'Laptop',
      'localName': 'ল্যাপটপ',
      'brand': 'Dell',
      'price': 75000,
      'quantity': 10,
      'category': 'Electronics',
      'purchaseHistory': [
        {
          'supplier': 'Tech Supplier Ltd.',
          'date': '2024-09-01',
          'quantity': 5,
          'purchasePrice': 72000,
        },
        {
          'supplier': 'Global IT Source',
          'date': '2024-10-10',
          'quantity': 5,
          'purchasePrice': 75000,
        },
      ],
    },
    {
      'name': 'Rice',
      'localName': 'চাল',
      'brand': 'ACI',
      'price': 60,
      'quantity': 20,
      'category': 'Grocery',
      'purchaseHistory': [
        {
          'supplier': 'Bangla Agro',
          'date': '2024-09-15',
          'quantity': 10,
          'purchasePrice': 58,
        },
        {
          'supplier': 'Grain House',
          'date': '2024-10-01',
          'quantity': 10,
          'purchasePrice': 62,
        },
      ],
    },
  ];

  List<Map<String, dynamic>> get filteredProducts {
    return allProducts.where((product) {
      final nameMatch = product['name'].toLowerCase().contains(
        searchText.toLowerCase(),
      );
      final categoryMatch =
          selectedCategory == 'All' || product['category'] == selectedCategory;
      return nameMatch && categoryMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Stock')),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) => setState(() => searchText = value),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search product...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 🧾 Category Scroll
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (_, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => selectedCategory = category),
                    selectedColor: Colors.indigo,
                    backgroundColor: Colors.grey[200],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                );
              },
            ),
          ),

          // 📋 Product List
          Expanded(
            child: filteredProducts.isEmpty
                ? Center(child: Text('No products found.'))
                : ListView.builder(
                    itemCount: filteredProducts.length,
                    itemBuilder: (_, index) {
                      final product = filteredProducts[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                 ItemDetailPage(item: product),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text('Local Name: ${product['localName']}'),
                                  Text('Brand: ${product['brand']}'),
                                  Text('Price: ৳${product['price']}'),
                                  Text('Quantity: ${product['quantity']} pcs'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
