import 'package:app_inventory/models/profile_model.dart';
import 'package:app_inventory/models/shift_model.dart';

class Cancellation {
  final int id;
  final String reason;
  final bool? isApproved;
  final String requestedAt;
  final CancellationSchedule schedule;

  Cancellation({
    required this.id,
    required this.reason,
    required this.isApproved,
    required this.requestedAt,
    required this.schedule,
  });

  factory Cancellation.fromJson(Map<String, dynamic> json) {
    return Cancellation(
      id: json['id'],
      reason: json['reason'],
      isApproved: json['is_approved'],
      requestedAt: json['requested_at'],
      schedule: CancellationSchedule.fromJson(json['schedule']),
    );
  }
}

class CancellationSchedule {
  final int id;
  final Shift shift;
  final UserProfile employee;
  final String assignedOn;

  CancellationSchedule({
    required this.id,
    required this.shift,
    required this.employee,
    required this.assignedOn,
  });

  factory CancellationSchedule.fromJson(Map<String, dynamic> json) {
    return CancellationSchedule(
      id: json['id'],
      shift: Shift.fromJson(json['shift']),
      employee: UserProfile.fromJson(json['employee']),
      assignedOn: json['assigned_on'],
    );
  }
}