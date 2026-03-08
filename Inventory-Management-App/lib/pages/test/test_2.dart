import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/schedule%20model/schedule_model.dart';
import 'package:app_inventory/models/shift_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ScheduleProvider {
  final String baseUrl;
  final Map<String, String> headersForAuth;

  ScheduleProvider({required this.baseUrl, required this.headersForAuth});

  Future<Schedule> fetchEmployeeSchedule(String date) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/schedule/employee-schedule/$date/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 200) {
        final scheduleData = json.decode(response.body) as List;
        print(
            '<><><><<><<><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>');
        print(scheduleData);

        final shifts = scheduleData.map((data) {
          final shiftData = data['shift'];

          // final employeesByType = (data['scheduled_employees'] as Map<String, dynamic>)
          //     .map((key, value) {
          //   final employees = (value as List<dynamic>)
          //       .map((item) => ScheduledUser.fromJson(item))
          //       .toList();
          //   return MapEntry(key, employees);
          // });

          return ShiftSchedule(
            shift: Shift(
              id: shiftData['id'],
              name: shiftData['name'],
              startTime: shiftData['start_time'],
              endTime: shiftData['end_time'],
              day: shiftData['day'],
            ),
            summary: data['summary'] != null
                ? (data['summary'] as List<dynamic>)
                    .map((item) => Summary.fromJson(item))
                    .toList()
                : [], 
            // summary: (data['summary'] as List<dynamic>)
            //     .map((item) => Summary.fromJson(item))
            //     .toList(),
            // scheduledEmployees: employeesByType,
          );
        }).toList();

        return Schedule(shifts: shifts);
      } else {
        throw Exception('Failed to fetch employee schedule');
      }
    } catch (e) {
      throw Exception('Failed to fetch employee schedule: $e');
    }
  }

  // Future<Schedule> fetchEmployeeSchedule(String date) async {
  //   try {
  //     final response = await http.get(
  //       Uri.parse('$baseUrl/schedule/employee-schedule/$date/'),
  //       headers: headersForAuth,
  //     );
  //     if (response.statusCode == 200) {
  //       final List<dynamic> scheduleData = json.decode(response.body);
  //       return Schedule.fromJson(scheduleData);
  //     } else {
  //       throw Exception('Failed to fetch employee schedule');
  //     }
  //   } catch (e) {
  //     throw Exception('Failed to fetch employee schedule: $e');
  //   }
  // }

  Future<void> fillScheduleRequest(int requestId) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/schedule/schedule-request/$requestId/'),
        headers: headersForAuth,
      );
      if (response.statusCode > 298 || response.statusCode < 200) {
        throw Exception('Failed to fill schedule request');
      }
    } catch (e) {
      throw Exception('Failed to fill schedule request: $e');
    }
  }

  Future<void> applyCancellation(int scheduleId, String reason) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/schedule/cancel-request/'),
        headers: headersForAuth,
        body: json.encode({
          'schedule': scheduleId,
          'reason': reason,
        }),
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to apply for cancellation');
      }
    } catch (e) {
      throw Exception('Failed to apply for cancellation: $e');
    }
  }
}

final scheduleProviderMoreTest = Provider<ScheduleProvider>((ref) {
  return ScheduleProvider(
    baseUrl: baseUrl,
    headersForAuth: headersForAuth,
  );
});
