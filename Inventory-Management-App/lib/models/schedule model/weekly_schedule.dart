import 'package:app_inventory/models/schedule%20model/schedule_model.dart';

class WeeklySchedule {
  final DateTime weekStart;
  final List<DailySchedule> days;

  WeeklySchedule({required this.weekStart, required this.days});
}

class DailySchedule {
  final DateTime date;
  final List<ShiftSchedule> shifts;

  DailySchedule({required this.date, required this.shifts});
}
