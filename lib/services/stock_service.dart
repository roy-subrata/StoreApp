class Stock {
  String itemName;
  int qty;
  double price;

  Stock({required this.itemName, required this.qty, required this.price});
}

class StockService {
  fetchStocks({
    required String search,
    required int page,
    required int pageSize,
  }) async {
    // Simulate a network call
    await Future.delayed(const Duration(seconds: 2));

    // Return dummy data
    return StockResponse(
      data: List.generate(
        pageSize,
        (index) => Stock(itemName: 'Item $index', qty: 12, price: index * 10.0),
      ),
      total: 100,
    );
  }
}

class StockResponse {
  final List<Stock> data;
  final int total;

  StockResponse({required this.data, required this.total});
}
