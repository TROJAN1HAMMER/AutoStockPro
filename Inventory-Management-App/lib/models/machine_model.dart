class Machine {
  final int id;
  final String name;
  final int upperBound;
  final int lowerBound;
  final int normalLevel;
  final String metric;

  Machine({
    required this.id,
    required this.name,
    required this.upperBound,
    required this.lowerBound,
    required this.normalLevel,
    required this.metric,
  });

  factory Machine.fromJson(Map<String, dynamic> json) {
    return Machine(
      id: json['id'],
      name: json['name'],
      upperBound: json['upper_bound'],
      lowerBound: json['lower_bound'],
      normalLevel: json['normal_level'],
      metric: json['metric'],
    );
  }
}

class MachineCondition {
  final int id;
  final Machine machine;
  final String recordedOn;
  final int? morningValue;
  final int? afternoonValue;
  final int? eveningValue;

  MachineCondition({
    required this.id,
    required this.machine,
    required this.recordedOn,
    this.morningValue,
    this.afternoonValue,
    this.eveningValue,
  });

  factory MachineCondition.fromJson(Map<String, dynamic> json) {
    return MachineCondition(
      id: json['id'],
      machine: Machine.fromJson(json['machine']),
      recordedOn: json['recorded_on'],
      morningValue: json['morning_value'],
      afternoonValue: json['afternoon_value'],
      eveningValue: json['evening_value'],
    );
  }
}

class MachineChartData {
  final Machine machine;
  final List<MachineCondition> records;

  MachineChartData({
    required this.machine,
    required this.records,
  });

  factory MachineChartData.fromJson(Map<String, dynamic> json) {
    return MachineChartData(
      machine: Machine.fromJson(json['machine']),
      records: (json['records'] as List)
          .map((record) => MachineCondition.fromJson(record))
          .toList(),
    );
  }
}

