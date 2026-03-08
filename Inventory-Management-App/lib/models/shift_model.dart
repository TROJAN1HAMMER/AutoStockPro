class Shift {
  final int id;
  final String name;
  final String startTime;
  final String endTime;
  final String day;

  Shift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.day,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'],
      name: json['name'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      day: json['day'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'start_time': startTime,
      'end_time': endTime,
      'day': day,
    };
  }
}

class EmployeeRequirement {
  final int id;
  final String employeeType;
  final int count;

  EmployeeRequirement({
    required this.id,
    required this.employeeType,
    required this.count,
  });

  factory EmployeeRequirement.fromJson(Map<String, dynamic> json) {
    return EmployeeRequirement(
      id: json['id'],
      employeeType: json['employee_type'],
      count: json['count'],
    );
  }
}

