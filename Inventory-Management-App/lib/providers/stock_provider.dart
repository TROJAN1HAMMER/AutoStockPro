import 'dart:convert';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/stock_item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

class InventoryNotifier extends StateNotifier<List<InventoryItem>> {
  InventoryNotifier() : super([]);

  Future<void> fetchInventory() async {
    final Uri url = Uri.parse('$baseUrl/inventory/stock-list/');

    try {
      final response = await http.get(url, headers: headersForAuth);

      print('Fetched inventory response: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        state = jsonList
            .map((json) => InventoryItem.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        print('Error fetching inventory: ${response.statusCode}');
        state = [];
      }
    } catch (e) {
      print('Error occurred: $e');
      state = [];
    }
  }
}


final stockInventoryProvider =
    StateNotifierProvider<InventoryNotifier, List<InventoryItem>>((ref) {
  return InventoryNotifier();
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredStockInventoryProvider = Provider<List<InventoryItem>>((ref) {
  final inventory = ref.watch(stockInventoryProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return inventory.where((item) {
    return item.product!.name.toLowerCase().contains(searchQuery.toLowerCase());
  }).toList();
});
