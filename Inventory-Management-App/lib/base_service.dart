import 'dart:convert';
import 'package:app_inventory/constants/const.dart';
import 'package:http/http.dart' as http;

class BaseService {
  Future<Map<String,dynamic>> call(Map<String, dynamic> body, String method, String url) async {
    Uri fetch = Uri.parse(baseUrl + url);
    http.Response response;

    final Map<String, String> headers = {
      'Authorization': 'Bearer $bearerToken',
      'Content-Type': 'application/json',
    };

    try {
      if (method == 'GET') {
        response = await http.get(fetch, headers: headers);
      } else if (method == 'POST') {
        response = await http.post(fetch, headers: headers, body: jsonEncode(body));
      } else if (method == 'PATCH') {
        response = await http.patch(fetch, headers: headers, body: jsonEncode(body));
      } else if (method == 'DELETE') {
        response = await http.delete(fetch, headers: headers);
      } else {
        throw Exception('Unsupported HTTP method');
      }

      if (response.statusCode.toString().startsWith('2')) {
        return jsonDecode(response.body);
      } else {
        return {'error': 'Request failed with status: ${response.statusCode}', 'body': response.body};
      }
    } catch (e) {
      return {'error': 'An exception occurred', 'exception': e.toString()};
      // print('<><><><<><<><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>');
    }
  }
}
