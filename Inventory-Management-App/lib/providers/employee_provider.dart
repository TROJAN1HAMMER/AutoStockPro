import 'dart:convert';
import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/profile_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final employeeProvider = FutureProvider<List<UserProfile>>((ref) async {
  final response = await http.get(Uri.parse('$baseUrl/user/employee/'),
      headers: headersForAuth);
  if (response.statusCode >= 200 && response.statusCode <= 290) {
    final List<dynamic> jsonList = jsonDecode(response.body);
    return jsonList.map((json) => UserProfile.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load employees');
  }
});
