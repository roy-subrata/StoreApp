import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  final List<Map<String, dynamic>> features = [
    {'title': 'Sale', 'icon': Icons.shopping_cart, 'route': "/sale"},
    {'title': 'Quick Sale', 'icon': Icons.flash_on, 'route': "/quick_sale"},
    {'title': 'Customer', 'icon': Icons.people, 'route': "/customer"},
    {'title': 'Purchase', 'icon': Icons.shopping_bag, 'route': "/purchase"},
    {'title': 'Product', 'icon': Icons.category, 'route': "/product"},
    {'title': 'Warehouses', 'icon': Icons.store, 'route': "/warehouses"},
    {'title': 'Employees', 'icon': Icons.person, 'route': "/employees"},
    {'title': 'Due List', 'icon': Icons.list, 'route': "/due_list"},
    {'title': 'Stock List', 'icon': Icons.inventory, 'route': "/stock_list"},
    {'title': 'Reports', 'icon': Icons.bar_chart, 'route': "/reports"},
    {'title': 'Sales List', 'icon': Icons.receipt_long, 'route': "/sales_list"},
    {
      'title': 'Purchase List',
      'icon': Icons.shopping_basket,
      'route': "/purchase_list",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text(
          "Sujan Motors & Glass House",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with store info
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Malawoori",
                        style: TextStyle(color: Colors.black, fontSize: 20),
                      ),
                      Text(
                        "সবার জন্য ফ্রি Plan",
                        style: TextStyle(color: Colors.black),
                      ),
                      // Text("9909 Days Left", style: TextStyle(color: Colors.black)),
                    ],
                  ),
                  Text(
                    "৳ 0",
                    style: TextStyle(color: Colors.black, fontSize: 24),
                  ),
                ],
              ),
            ),

            // Today's Summary Card
            Card(
              margin: EdgeInsets.all(16),
              color: Colors.deepPurple.shade100,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryItem("Sales", "৳ 0"),
                    _summaryItem("Purchased", "৳ 0"),
                    _summaryItem("Loss/Profit", "৳ 0"),
                    _summaryItem("Expense", "৳ 0"),
                  ],
                ),
              ),
            ),

            // Feature Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: features.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final item = features[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, item['route']);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.deepPurple.shade200,
                          child: Icon(item['icon'], color: Colors.white),
                        ),
                        SizedBox(height: 8),
                        Text(item['title'], style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Reports",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Setting"),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text(value),
      ],
    );
  }
}
