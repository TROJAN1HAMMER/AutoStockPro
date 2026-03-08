import 'package:app_inventory/models/shift_model.dart';

class Schedule {
  final List<ShiftSchedule> shifts;

  Schedule({required this.shifts});

  factory Schedule.fromJson(List<dynamic> json) {
    return Schedule(
      shifts: json.map((shiftJson) => ShiftSchedule.fromJson(shiftJson)).toList(),
    );
  }
}

class ShiftSchedule {
  final Shift shift;
  final List<Summary> summary;
  final Map<String, List<ScheduledUser>>? scheduledEmployees;

  ShiftSchedule({
    required this.shift,
    required this.summary,
    this.scheduledEmployees,
  });

  factory ShiftSchedule.fromJson(Map<String, dynamic> json) {
    return ShiftSchedule(
      shift: Shift.fromJson(json['shift']),
      summary: (json['summary'] as List<dynamic>)
          .map((item) => Summary.fromJson(item))
          .toList(),
      scheduledEmployees: (json['scheduled_employees'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>).map((item) => ScheduledUser.fromJson(item)).toList(),
        ),
      ),
    );
  }
}

// class Schedule {
//   final List<ShiftSchedule> shifts;

//   Schedule({required this.shifts});

//   factory Schedule.fromJson(List<dynamic> json) {
//     return Schedule(
//       shifts: json.map((shiftJson) => ShiftSchedule.fromJson(shiftJson)).toList(),
//     );
//   }
// }

// class ShiftSchedule {
//   final int id;
//   final Shift shift;
//   final DateTime? punchIn;
//   final DateTime? punchOut;

//   ShiftSchedule({
//     required this.id,
//     required this.shift,
//     this.punchIn,
//     this.punchOut,
//   });

//   factory ShiftSchedule.fromJson(Map<String, dynamic> json) {
//     return ShiftSchedule(
//       id: json['id'],
//       shift: Shift.fromJson(json['shift']),
//       punchIn: json['punch_in'] != null ? DateTime.parse(json['punch_in']) : null,
//       punchOut: json['punch_out'] != null ? DateTime.parse(json['punch_out']) : null,
//     );
//   }
// }

class Summary {
  final String employeeType;
  final int required;
  final int assigned;

  Summary({
    required this.employeeType,
    required this.required,
    required this.assigned,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      employeeType: json['employee_type'] ?? '',
      required: json['required'] ?? 0,
      assigned: json['assigned'] ?? 0,
    );
  }
}

class ScheduledUser {
  final String employeeType;
  final String firstName;
  final String lastName;
  final String? email;
  final String mobileNumber;
  final String profilePhoto;
  final String employeeId;
  final int scheduleId;
  final double thisWeekWorkingHours;
  final double pay;

  ScheduledUser({
    required this.employeeType,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.mobileNumber,
    required this.profilePhoto,
    required this.employeeId,
    required this.scheduleId,
    required this.thisWeekWorkingHours,
    required this.pay,
  });

  factory ScheduledUser.fromJson(Map<String, dynamic> json) {
    return ScheduledUser(
      employeeType: json['employee_type'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'],
      mobileNumber: json['mobile_number'] ?? '',
      profilePhoto: json['profile_photo'] ?? '',
      employeeId: json['employee_id'] ?? '',
      scheduleId: json['schedule_id'] ?? 0,
      thisWeekWorkingHours: (json['this_week_working_hours'] ?? 0).toDouble(),
      pay: (json['pay'] ?? 0).toDouble(),
    );
  }
}