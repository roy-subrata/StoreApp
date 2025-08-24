import 'package:flutter/material.dart';
import 'package:pos/views/customer_list_page.dart';
import 'package:pos/views/pos_order_page.dart';
import 'package:pos/views/stock_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final List<String> menuTitles = ['Stock', 'Purchase', 'Customer', 'Supplier'];
  final List<IconData> menuIcons = [
    Icons.inventory,
    Icons.shopping_cart,
    Icons.people,
    Icons.business,
  ];

  void _onMenuTap(String title) {
    if (title == 'Stock') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => StockPage()));
    }
    if (title == 'Purchase') {
      // Navigate to Purchase Page
    }
    if (title == 'Customer') {
      // Navigate to Customer Page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CustomerListPage(title: "Customers", selection: false)),
      );
    }
    if (title == 'Supplier') {
      // Navigate to Supplier Page
    }
    if (title == 'Settings') {
      // Navigate to Settings Page
    }
  }

  int _selectedIndex = 0;
  void _onBottomTap(int index) {
    setState(() {
      _selectedIndex = index;
      if (_selectedIndex == 0) {
        // Navigate to Home
      } else if (_selectedIndex == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => POSOrderPage()),
        );
      } else if (_selectedIndex == 2) {
        // Navigate to Profile
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard'), centerTitle: true),
      backgroundColor: Colors.yellow,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: menuTitles.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => _onMenuTap(menuTitles[index]),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(menuIcons[index], size: 48, color: Colors.indigo),
                    SizedBox(height: 12),
                    Text(
                      menuTitles[index],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onBottomTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.post_add), label: 'Pos'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
