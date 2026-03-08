class AvailabilitySlot {
  final int id;
  final String day;
  final String startTime;
  final String endTime;

  AvailabilitySlot({required this.id, required this.day, required this.startTime, required this.endTime});

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      id: json['id'],
      day: json['day'],
      startTime: json['start_time'],
      endTime: json['end_time'],
    );
  }
}
