import 'package:flutter/material.dart';
import 'package:pos/services/api_config.dart';
import 'package:pos/views/customer_list_page.dart';
import 'package:pos/views/dashboard_page.dart';
import 'package:pos/views/product_list_page.dart';
import 'package:pos/views/purchase_page.dart';
import 'package:pos/views/sale_page.dart';
import 'package:pos/views/temp_stock_form.dart';
import 'package:pos/views/temp_stock_list.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.initialize();

  runApp(RoyStoreApp());
}

class RoyStoreApp extends StatelessWidget {

  const RoyStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DashboardPage(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/sale': (context) => SalePage(title: "Sales"),
        '/customer': (context) =>
            CustomerListPage(selection: false, title: "Customer"),
        '/product': (context) => ProductListPage(title: "Product",selection: false,),
        '/purchase': (context) => PurchasePage(title: 'Purchase'),
        '/stock_list': (context) => TempStockListPage(selection: false, title: 'Stock List',),
        '/temp_stock_form': (context) => TemporaryStockFormPage(),

        // Add more as needed
      },
    );
  }
}
