import 'package:app_inventory/models/shift_model.dart';

class ScheduleRequest {
  final int id;
  final Shift shift;
  final bool isFilled;
  final bool isEligible;
  final String date;

  ScheduleRequest({
    required this.id,
    required this.shift,
    required this.isFilled,
    required this.isEligible,
    required this.date,
  });

  factory ScheduleRequest.fromJson(Map<String, dynamic> json) {
    return ScheduleRequest(
      id: json['id'],
      shift: Shift.fromJson(json['shift']),
      isFilled: json['is_filled'],
      isEligible: json['is_eligible'],
      date: json['date'],
    );
  }
}

