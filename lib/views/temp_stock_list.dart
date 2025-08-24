import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/services/temp_stock_model.dart';
import 'package:pos/views/temp_stock_form.dart';


class TempStockListPage extends StatefulWidget {
  final String title;
  final bool selection;
  const TempStockListPage({
    super.key,
    required this.selection,
    required this.title,
  });

  @override
  State<TempStockListPage> createState() => _TempStockListPageState();
}

class _TempStockListPageState extends State<TempStockListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<TempStock> tempStocks = [];
  String searchText = '';
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    fetchtempStock();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          hasMore) {
        fetchtempStock();
      }
    });
  }

  Future<void> fetchtempStock() async {
    setState(() => isLoading = true);

    final response = await TempStockService().getTemporaryStocks(
      search: searchText,
      page: currentPage,
      pageSize: 20,
    );

    setState(() {
      isLoading = false;
      currentPage++;
      tempStocks.addAll(response.data);
      hasMore = tempStocks.length < response.total;
    });
  }

  void _confirmDelete(BuildContext context, TempStock tempStock) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete TempStock'),
        content: Text('Are you sure you want to delete "${tempStock.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
             await TempStockService().removeTemporaryStock(tempStock.id);
              setState(() {
                tempStocks.remove(tempStock);
                _searchController.clear();
              });
              Navigator.pop(context, true);
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToEditTempStock(TempStock tempStock) async {
    final result = await Navigator.push<TempStock>(
      context,
      MaterialPageRoute(builder: (_) => TemporaryStockFormPage(existingStock: tempStock)),
    );

    if (result != null) {
      final index = tempStocks.indexWhere((c) => c.id == result.id);
      if (index != -1) {
        setState(() {
          tempStocks[index] = result; // Update existing TempStock
        });
      }
    }
  }

  Future<void> _navigateToAddTempStock() async {
    final result = await Navigator.push<TempStock>(
      context,
      MaterialPageRoute(builder: (_) => TemporaryStockFormPage()),
    );

    if (result != null) {
      setState(() {
        tempStocks.insert(0, result); // Add new TempStock at top
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddTempStock,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 500), () {
                  setState(() {
                    searchText = _searchController.text;
                    currentPage = 1;
                    tempStocks.clear();
                    fetchtempStock();
                  });
                });
              },
              decoration: InputDecoration(
                labelText: 'Search tempStock',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: tempStocks.isEmpty && !isLoading
                  ? Center(child: Text('No tempStock found.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: tempStocks.length,
                      itemBuilder: (_, index) {
                        final tempStock = tempStocks[index];
                        return Card(
                          child: ListTile(
                            title: Text(tempStock.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Name: ${tempStock.name}'),
                                Text('Phone: ${tempStock.localName}'),
                                Text('Email: ${tempStock.quanity}'),
                                Text('Address: ${tempStock.sellPrice}'),
                              ],
                            ),
                            onTap: () {
                              if (widget.selection) {
                                Navigator.pop<TempStock>(context, tempStock);
                              }
                            },
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToEditTempStock(tempStock);
                                } else if (value == 'delete') {
                                  _confirmDelete(context, tempStock);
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
}
