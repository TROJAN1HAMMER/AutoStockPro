import 'dart:convert';
import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/stock_item_model.dart';
import 'package:http/http.dart' as http;


class InventoryService {
  static Future<bool> updateInventoryItem(String qrCode, InventoryItem item) async {
    final url = Uri.parse('$baseUrl/inventory/qrcode/$qrCode/');
    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $bearerToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'stage': item.stage,
        'product': item.product!.id,
        'expiry_at': item.expiryAt!.toIso8601String(),
        'condition': item.condition,
        'cost': item.cost,
        'available_percent': item.availablePercent,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to update inventory item');
    }
  }
}

