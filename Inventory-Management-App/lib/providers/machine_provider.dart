import 'dart:convert';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/pages/special_powers/machine/machine_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/machine_model.dart';
import 'package:http/http.dart' as http;

final machineProvider = FutureProvider<List<Machine>>((ref) async {
  final response = await http.get(Uri.parse('$baseUrl/restaurant/machine/'),
      headers: headersForAuth);
  if (response.statusCode >= 200 && response.statusCode <= 290) {
    final List<dynamic> jsonList = jsonDecode(response.body);
    return jsonList.map((json) => Machine.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load machines');
  }
});


final machineConditionProvider = FutureProvider.family<List<MachineCondition>, String>(
  (ref, date) async {
    return MachineService.getMachineConditions(date);
  },
);

final abnormalMachineConditionProvider = FutureProvider<List<MachineCondition>>(
  (ref) async {
    return MachineService.getAbnormalMachineConditions();
  },
);

final machineChartDataProvider = FutureProvider.family<MachineChartData, int>(
  (ref, machineId) async {
    return MachineService.getMachineChartData(machineId);
  },
);

