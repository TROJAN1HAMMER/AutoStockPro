import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/profile_model.dart';
import 'package:app_inventory/models/schedule%20model/cancellation.dart';
import 'package:app_inventory/models/schedule%20model/schedule_model.dart';
import 'package:app_inventory/models/schedule%20model/schedule_request_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ScheduleNotifier extends StateNotifier<AsyncValue<Schedule>> {
  ScheduleNotifier() : super(const AsyncValue.loading());

  Future<void> getSchedule(String date) async {
    state = const AsyncValue.loading();
    try {
      final response = await http.get(
          Uri.parse('$baseUrl/schedule/branch-schedule/$date/'),
          headers: headersForAuth);
      if (response.statusCode == 200) {
        final scheduleData = json.decode(response.body);
        final schedule = Schedule.fromJson(scheduleData);
        state = AsyncValue.data(schedule);
      } else {
        throw Exception('Failed to load schedule');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> createDefaultSchedule(String date) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/schedule/branch-schedule/$date/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 201) {
        await getSchedule(date);
      } else {
        throw Exception('Failed to create default schedule');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> removeSchedule(String date) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/schedule/branch-schedule/$date/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 204) {
        await getSchedule(date);
      } else {
        throw Exception('Failed to delete schedule');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<List<UserProfile>> getAvailableEmployees(
      String date, int shiftId, String employeeType) async {
    try {
      final response = await http.get(
          Uri.parse(
              '$baseUrl/schedule/available-employees/$date/?shift=$shiftId&employee_type=$employeeType'),
          headers: headersForAuth);
      if (response.statusCode == 200) {
        final employeesData = json.decode(response.body);
        return (employeesData as List)
            .map((item) => UserProfile.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load available employees');
      }
    } catch (e) {
      throw Exception('Failed to load available employees: $e');
    }
  }

  Future<void> addEmployeeToSchedule(
      String date, int shiftId, int employeeId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/schedule/employee-schedule/$date/'),
        headers: headersForAuth,
        body: json.encode({
          'shift': shiftId,
          'employee': employeeId,
        }),
      );
      if (response.statusCode == 201) {
        await getSchedule(date);
      } else {
        throw Exception('Failed to add employee to schedule');
      }
    } catch (e) {
      throw Exception('Failed to add employee to schedule: $e');
    }
  }

  Future<void> removeEmployeeFromSchedule(int scheduleId, String date) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/schedule/employee-schedule/$scheduleId/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 204) {
        await getSchedule(date);
      } else {
        throw Exception('Failed to remove employee from schedule');
      }
    } catch (e) {
      throw Exception('Failed to remove employee from schedule: $e');
    }
  }

  Future<void> sendScheduleRequest(
      String date, int shiftId, String employeeType) async {
    try {
      final response =
          await http.post(Uri.parse('$baseUrl/schedule/schedule-request/'),
              headers: headersForAuth,
              body: json.encode({
                'date': date,
                'shift': shiftId,
                'employee_type': employeeType,
              }));
      if (response.statusCode != 201) {
        throw Exception('failed to send request');
      }
    } catch (e) {
      throw Exception('Failed to send schedule request: $e');
    }
  }

  Future<Schedule> fetchEmployeeSchedule(String date) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/schedule/employee-schedule/$date/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 200) {
        final List<dynamic> scheduleData = json.decode(response.body);
        return Schedule.fromJson(scheduleData);
      } else {
        throw Exception('Failed to fetch employee schedule');
      }
    } catch (e) {
      throw Exception('Failed to fetch employee schedule: $e');
    }
  }

  Future<List<ScheduleRequest>> fetchScheduleRequests() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/schedule/schedule-request/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 200) {
        final requestsData = json.decode(response.body) as List;
        return requestsData
            .map((data) => ScheduleRequest.fromJson(data))
            .toList();
      } else {
        throw Exception('Failed to fetch schedule requests');
      }
    } catch (e) {
      throw Exception('Failed to fetch schedule requests: $e');
    }
  }

  Future<void> fillScheduleRequest(int requestId) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/schedule/schedule-request/$requestId/'),
        headers: headersForAuth,
      );
      if (response.statusCode > 298 && response.statusCode < 200) {
        throw Exception('Failed to fill schedule request');
      } else {
        // await fetchScheduleRequests();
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

  Future<List<Cancellation>> fetchPastCancellations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/schedule/cancel-request/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 200) {
        final cancellationsData = json.decode(response.body) as List;
        return cancellationsData
            .map((data) => Cancellation.fromJson(data))
            .toList();
      } else {
        throw Exception('Failed to fetch past cancellations');
      }
    } catch (e) {
      throw Exception('Failed to fetch past cancellations: $e');
    }
  }

  Future<List<Cancellation>> fetchReceivedCancellations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/schedule/cancel-request/received/'),
        headers: headersForAuth,
      );
      if (response.statusCode == 200) {
        final cancellationsData = json.decode(response.body) as List;
        return cancellationsData
            .map((data) => Cancellation.fromJson(data))
            .toList();
      } else {
        throw Exception('Failed to fetch received cancellations');
      }
    } catch (e) {
      throw Exception('Failed to fetch received cancellations: $e');
    }
  }

  Future<void> updateCancellationRequest(
      int cancellationId, bool isApproved) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/schedule/cancel-request/$cancellationId/'),
        headers: headersForAuth,
        body: json.encode({'is_approved': isApproved}),
      );
      if (response.statusCode == 200) {
        // throw Exception('Failed to update cancellation request');
        await fetchReceivedCancellations();
      }
    } catch (e) {
      // throw Exception('Failed to update cancellation request: $e');
    }
  }
}

final scheduleProvider =
    StateNotifierProvider<ScheduleNotifier, AsyncValue<Schedule>>((ref) {
  return ScheduleNotifier();
});

final pastCancellationsProvider =
    FutureProvider<List<Cancellation>>((ref) async {
  final scheduleNotifier = ref.watch(scheduleProvider.notifier);
  return await scheduleNotifier.fetchPastCancellations();
});

final receivedCancellationsProvider =
    FutureProvider<List<Cancellation>>((ref) async {
  final scheduleNotifier = ref.watch(scheduleProvider.notifier);
  return await scheduleNotifier.fetchReceivedCancellations();
});
