import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pos/services/stock_service.dart';

class StockListPage extends StatefulWidget {
  final String title;
  final bool selection;
  const StockListPage({
    super.key,
    required this.selection,
    required this.title,
  });

  @override
  State<StockListPage> createState() => _StockListPageState();
}

class _StockListPageState extends State<StockListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Stock> stocks = [];

  String searchText = '';
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  Timer? _debounce;

  @override
  void dispose() {
    super.dispose();
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
  }

  @override
  void initState() {
    super.initState();
    fetchStocks();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        fetchStocks();
      }
    });
  }

  Future<void> fetchStocks() async {
    setState(() => isLoading = true);

    final response = await StockService().fetchStocks(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      stocks.addAll(response.data);
      hasMore = stocks.length < response.total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: () {})],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Stocks',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    searchText = '';
                    currentPage = 1;
                    stocks.clear();
                    fetchStocks();
                  },
                ),
              ),
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  searchText = value;
                  currentPage = 1;
                  stocks.clear();
                  fetchStocks();
                });
              },
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: stocks.length + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == stocks.length) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final stock = stocks[index];
                  return ListTile(
                    title: Text(stock.itemName),
                    subtitle: Text('Price: ${stock.price}'),
                    onTap: () {
                         Navigator.pop<Stock>(context, stock);
                    },
                  );
                },
              ),
            ),
            if (isLoading) const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
