import 'dart:convert';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/pay_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final employeePayProvider = FutureProvider<List<EmployeePay>>((ref) async {
  final response = await http.get(
    Uri.parse('$baseUrl/restaurant/emp-pay/'),
    headers: headersForAuth,
  );

  if (response.statusCode >= 200 && response.statusCode < 250) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => EmployeePay.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load employee pay details');
  }
});


final employeeEarningProvider = FutureProvider<EmployeeEarning>((ref) async {
  final response = await http.get(
    Uri.parse('$baseUrl/schedule/employee-earning/'),
    headers: {
      'Authorization': 'Bearer $bearerToken',
      'Content-Type': 'application/json',
    },
  );

  if (response.statusCode == 200) {
    return EmployeeEarning.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Failed to fetch employee earnings');
  }
});