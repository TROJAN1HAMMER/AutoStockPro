import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/machine_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MachineService {
  static const String baseURL = '$baseUrl/restaurant/machine/';

  static Future<Machine> addMachine(Machine machine) async {
    final response = await http.post(
      Uri.parse(baseURL),
      headers: headersForAuth,
      body: json.encode({
        'name': machine.name,
        'upper_bound': machine.upperBound,
        'lower_bound': machine.lowerBound,
        'normal_level': machine.normalLevel,
        'metric': machine.metric,
      }),
    );

    if (response.statusCode == 201) {
      return Machine.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to add machine');
    }
  }

  static Future<void> deleteMachine(int id) async {
    final response = await http.delete(Uri.parse('$baseURL$id/'), headers: headersForAuth);

    if (response.statusCode >= 254 && response.statusCode < 200) {
      throw Exception('Failed to delete machine');
    }

    
  }

  static Future<List<MachineCondition>> getMachineConditions(String date) async {
    final response = await http.get(
      Uri.parse('$baseUrl/restaurant/machine-condition/overall/$date/'),
      headers: headersForAuth,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => MachineCondition.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load machine conditions for $date');
    }
  }

  static Future<List<MachineCondition>> getAbnormalMachineConditions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/restaurant/machine-condition/overall/abnormal/'),
      headers: headersForAuth,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => MachineCondition.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load abnormal machine conditions');
    }
  }

  static Future<void> updateMachineCondition(int id, String when, int value) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/restaurant/machine-condition/$id/'),
      headers: {...headersForAuth, 'Content-Type': 'application/json'},
      body: json.encode({
        'when': when,
        'value': value,
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    } else {
      throw Exception('Failed to update machine condition');
    }
  }

  static Future<MachineChartData> getMachineChartData(int machineId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/restaurant/machine-condition/chart/$machineId/'),
      headers: headersForAuth,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return MachineChartData.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load machine chart data');
    }
  }
}

