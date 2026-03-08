import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/shift_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


final shiftsProvider = StateNotifierProvider<ShiftsNotifier, AsyncValue<List<Shift>>>((ref) {
  return ShiftsNotifier();
});

class ShiftsNotifier extends StateNotifier<AsyncValue<List<Shift>>> {
  ShiftsNotifier() : super(const AsyncValue.loading()) {
    fetchShifts();
  }

  Future<void> fetchShifts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/restaurant/shift/'), headers: headersForAuth);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        state = AsyncValue.data(jsonList.map((json) => Shift.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load shifts');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addShift(Shift shift) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/restaurant/shift/'),
         headers: headersForAuth,
        body: json.encode(shift.toJson()),
      );
      if (response.statusCode == 201) {
        fetchShifts();
      } else {
        throw Exception('Failed to add shift');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteShift(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/restaurant/shift/$id/'), headers: headersForAuth);
      if (response.statusCode == 204) {
        fetchShifts();
      } else {
        throw Exception('Failed to delete shift');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final employeeRequirementProvider = StateNotifierProvider.family<EmployeeRequirementNotifier, AsyncValue<List<EmployeeRequirement>>, int>((ref, shiftId) {
  return EmployeeRequirementNotifier(shiftId);
});

class EmployeeRequirementNotifier extends StateNotifier<AsyncValue<List<EmployeeRequirement>>> {
  final int shiftId;

  EmployeeRequirementNotifier(this.shiftId) : super(const AsyncValue.loading()) {
    fetchRequirements();
  }

  Future<void> fetchRequirements() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/restaurant/emp-requirement/$shiftId/'),headers: headersForAuth);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        state = AsyncValue.data(jsonList.map((json) => EmployeeRequirement.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load employee requirements');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateRequirement(int requirementId, int count) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/restaurant/emp-requirement/$requirementId/'),
        headers: headersForAuth,
        body: json.encode({'count': count}),
      );
      if (response.statusCode == 200) {
        fetchRequirements();
      } else {
        throw Exception('Failed to update requirement');
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

