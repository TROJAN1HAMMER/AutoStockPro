class EmployeePay {
  final int id;
  final String employeeType;
  final int payPerHour;
  final int overtimeExtraPayPercent;

  EmployeePay({
    required this.id,
    required this.employeeType,
    required this.payPerHour,
    required this.overtimeExtraPayPercent,
  });

  factory EmployeePay.fromJson(Map<String, dynamic> json) {
    return EmployeePay(
      id: json['id'],
      employeeType: json['employee_type'],
      payPerHour: json['pay_per_hour'],
      overtimeExtraPayPercent: json['overtime_extra_pay_percent'],
    );
  }
}


class EmployeeEarning {
  final List<DailyDetail> dailyDetails;
  final double totalHours;
  final double overtimeHours;
  final double totalPay;
  final double overtimePay;
  final double grandTotalPay;

  EmployeeEarning({
    required this.dailyDetails,
    required this.totalHours,
    required this.overtimeHours,
    required this.totalPay,
    required this.overtimePay,
    required this.grandTotalPay,
  });

  factory EmployeeEarning.fromJson(Map<String, dynamic> json) {
    return EmployeeEarning(
      dailyDetails: (json['daily_details'] as List)
          .map((e) => DailyDetail.fromJson(e))
          .toList(),
      totalHours: (json['total_hours'] as num).toDouble(),
      overtimeHours: (json['overtime_hours'] as num).toDouble(),
      totalPay: (json['total_pay'] as num).toDouble(),
      overtimePay: (json['overtime_pay'] as num).toDouble(),
      grandTotalPay: (json['grand_total_pay'] as num).toDouble(),
    );
  }
}

class DailyDetail {
  final String date;
  final double hours;
  final double pay;

  DailyDetail({
    required this.date,
    required this.hours,
    required this.pay,
  });

  factory DailyDetail.fromJson(Map<String, dynamic> json) {
    return DailyDetail(
      date: json['date'],
      hours: (json['hours'] as num).toDouble(),
      pay: (json['pay'] as num).toDouble(),
    );
  }
}