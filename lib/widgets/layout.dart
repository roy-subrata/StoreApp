import 'package:flutter/material.dart';
import 'package:pos/widgets/menu_item.dart';

class Layout extends StatelessWidget {
  const Layout({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: EdgeInsets.all(16.0),
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Today\'s Summary: ${DateTime.now().toLocal()}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Text('Sales: 0'),
                    Text(' | Orders: 0'),
                    Text(' | Customers: 0'),
                    Text(' | Customers: 0'),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            children: [
              MenuItem(title: 'Dashboard', icon: Icons.dashboard),
              MenuItem(title: 'Orders', icon: Icons.shopping_cart),
              MenuItem(title: 'Products', icon: Icons.inventory),
              MenuItem(title: 'Customers', icon: Icons.people),
              MenuItem(title: 'Reports', icon: Icons.bar_chart),
              MenuItem(title: 'Settings', icon: Icons.settings),
            ],
          ),
        ),
      ],
    );
  }
}
