import 'dart:convert';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/availabilty_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final availabilityProvider = StateNotifierProvider<AvailabilityNotifier, List<AvailabilitySlot>>((ref) {
  return AvailabilityNotifier();
});

class AvailabilityNotifier extends StateNotifier<List<AvailabilitySlot>> {
  AvailabilityNotifier() : super([]) {
    fetchAvailability();
  }

  Future<void> fetchAvailability() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/user/availability/'), headers: headersForAuth);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        state = data.map((slot) => AvailabilitySlot.fromJson(slot)).toList();
      } else {
        throw Exception('Failed to load availability');
      }
    } catch (e) {
      print('Error fetching availability: $e');
    }
  }

  Future<void> addSlot(String day, String startTime, String endTime) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/availability/'),
        body: json.encode({
          'day': day,
          'start_time': startTime,
          'end_time': endTime,
        }),
        headers: headersForAuth,
      );
      if (response.statusCode == 201) {
        await fetchAvailability();
      } else {
        throw Exception('Failed to add slot');
      }
    } catch (e) {
      print('Error adding slot: $e');
    }
  }

  Future<void> deleteSlot(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/user/availability/$id/'), headers: headersForAuth);
      if (response.statusCode == 204) {
        state = state.where((slot) => slot.id != id).toList();
      } else {
        throw Exception('Failed to delete slot');
      }
    } catch (e) {
      print('Error deleting slot: $e');
    }
  }
}
