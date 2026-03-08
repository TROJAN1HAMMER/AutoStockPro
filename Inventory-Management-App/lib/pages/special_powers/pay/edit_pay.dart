part of 'pay_page.dart';

Future<void> updateEmployeePay(int id, int payPerHour, int overtimeExtraPayPercent) async {
  final response = await http.patch(
    Uri.parse('$baseUrl/restaurant/emp-pay/$id/'),
    headers: headersForAuth,
    body: jsonEncode({
      'pay_per_hour': payPerHour,
      'overtime_extra_pay_percent': overtimeExtraPayPercent,
    }),
  );

  if (response.statusCode < 200 && response.statusCode > 290) {
    throw Exception('Failed to update employee pay details');
  }
}

