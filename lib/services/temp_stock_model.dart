class TempStock {
  final String id;
  final String name;
  final String localName;
  final String? partNo;
  final double buyPrice;
  final double sellPrice;
  final int quanity;
  final String unit;
  final String? supplier;
  final String? category;
  final String? brand;
  final String? note;

  TempStock({
    required this.id,
    required this.name,
    required this.localName,
    this.partNo,
    required this.buyPrice,
    required this.sellPrice,
    required this.quanity,
    required this.unit,
    this.supplier,
    this.category,
    this.brand,
    this.note,
  });
  factory TempStock.fromJson(Map<String, dynamic> json) {
    return TempStock(
      id: json['id'],
      name: json['name'],
      localName: json['localName'],
      partNo: json['partNo'],
      category: json['category'],
      brand: json['brand'],
      supplier: json['supplier'],
      quanity: json['quanity'],
      buyPrice: json['buyPrice'],
      sellPrice: json['sellPrice'],
      unit: json['unit'],
      note: json['note'],
    );
  }

  Map<String, dynamic> toPostJson() {
    return {
      'name': name,
      'localName': localName,
      'partNo': partNo,
      'category': category,
      'brand': brand,
      'supplier': supplier,
      'quanity': quanity,
      'buyingPrice': buyPrice,
      'sellPrice': sellPrice,
      'unit': unit,
      'note': note,
    };
  }

  Map<String, dynamic> toPutJson() {
    return {
      'id': id,
      'name': name,
      'localName': localName,
      'partNo': partNo,
      'brand': category,
      'category': category,
      'supplier':supplier,
      'buyingPrice': buyPrice,
      'sellPrice': sellPrice,
            'quanity': quanity,
      'unit': unit,
      'note': note,
    };
  }

  @override
  String toString() {
    return 'TempStock{id: $id, name: $name, quanity: $quanity, unit: $unit, supplier: $supplier, category: $category, brand: $brand';
  }
}

class PagedTempStockResponse {
  final List<TempStock> data;
  final int total;
  final int page;
  final int pageSize;

  PagedTempStockResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PagedTempStockResponse.fromJson(Map<String, dynamic> json) {
    return PagedTempStockResponse(
      data: (json['data'] as List)
          .map((item) => TempStock.fromJson(item))
          .toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['pageSize'],
    );
  }
}

class TempStockService {
  final List<TempStock> _temporaryStocks = [];

  void addTemporaryStock(TempStock stock) {
    _temporaryStocks.add(stock);
  }

Future<PagedTempStockResponse> getTemporaryStocks({
  String search = '',
  int page = 1,
  int pageSize = 20,
}) {
  // Filter by search text
  final filtered = _temporaryStocks.where((stock) {
    return stock.name.toLowerCase().contains(search.toLowerCase());
  }).toList();

  // Pagination
  final startIndex = (page - 1) * pageSize;
  final endIndex = startIndex + pageSize;
  final pagedData = filtered.sublist(
    startIndex,
    endIndex > filtered.length ? filtered.length : endIndex,
  );

  // Return as Future
  return Future.value(
    PagedTempStockResponse(
      data: List.unmodifiable(pagedData),
      total: filtered.length,
      page: page,
      pageSize: pageSize,
    ),
  );
}


  Future<List<TempStock>> getTemporaryStocksByCategoryAsync(
    String categoryId,
  ) async {
    return _temporaryStocks
        .where((stock) => stock.category == categoryId)
        .toList();
  }

  Future<List<TempStock>> getTemporaryStocksBySupplierAsync(
    String supplierId,
  ) async {
    return _temporaryStocks
        .where((stock) => stock.supplier == supplierId)
        .toList();
  }

  Future<List<TempStock>> getTemporaryStocksByBrandAsync(String brandId) async {
    return _temporaryStocks.where((stock) => stock.brand == brandId).toList();
  }

  Future<List<TempStock>> getTemporaryStocksByName(String name) async {
    return _temporaryStocks
        .where((stock) => stock.name.toLowerCase().contains(name.toLowerCase()))
        .toList();
  }

  Future<TempStock> updateTemporaryStock(
    String id,
    TempStock updatedStock,
  ) async {
    final index = _temporaryStocks.indexWhere((stock) => stock.id == id);
    if (index != -1) {
      _temporaryStocks[index] = updatedStock;
    }
    return _temporaryStocks[index];
  }

  Future<void> removeTemporaryStock(String id) async {
    _temporaryStocks.removeWhere((stock) => stock.id == id);
  }
}
