import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/menu_model.dart';
import '../constants/const.dart'; 

final menuItemsProvider = FutureProvider<List<MenuItem>>((ref) async {
  final response = await http.get(Uri.parse('$baseUrl/order/menu-item/'), headers: headersForAuth);
  if (response.statusCode == 200) {
    final List<dynamic> jsonList = jsonDecode(response.body);
    return jsonList.map((json) => MenuItem.fromJson(json)).toList();
  } else {
    throw Exception('Failed to fetch menu items');
  }
});
