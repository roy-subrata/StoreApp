import 'package:flutter/material.dart';
import 'package:pos/views/pos_order_page.dart';

class BottomNavigation extends StatelessWidget {
  final List<String> menuTitles = [
    'Dashboard',
    'POS Orders',
    'Reports',
    'Settings',
  ];

  final List<IconData> menuIcons = [
    Icons.dashboard,
    Icons.post_add,
    Icons.bar_chart,
    Icons.settings,
  ];

  BottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      items: List.generate(menuTitles.length, (index) {
        return BottomNavigationBarItem(
          icon: Icon(menuIcons[index]),
          label: menuTitles[index],
        );
      }),
      onTap: (index) {
        switch (index) {
          case 0:
            break;
          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => POSOrderPage()),
            );
            break;
          case 2:
            // Navigate to Reports Page
            break;
          case 3:
            // Navigate to Settings Page
            break;
        }
      },
    );
  }
}
