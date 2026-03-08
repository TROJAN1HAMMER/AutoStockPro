import 'dart:convert';
import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/product_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final productProvider = FutureProvider<List<Product>>((ref) async {
  final response = await http.get(Uri.parse('$baseUrl/inventory/raw-material/'), headers: headersForAuth);

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Product.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load products');
  }
});

final addButtonPressedProvider = StateProvider<bool>((ref) => false);
final selectedMetricProvider = StateProvider<String>((ref) => ''); 
final selectedUsageMetricProvider = StateProvider<String>((ref) => ''); 