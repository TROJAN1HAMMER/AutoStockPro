class Stage {
  final int id;
  final String stage;

  Stage({required this.id, required this.stage});

  factory Stage.fromJson(Map<String, dynamic> json) {
    return Stage(
      id: json['id'],
      stage: json['stage'],
    );
  }
}

class InventoryInfo {
  final List<Stage> stages;
  final List<String> metrics;
  final List<String> conditions;
  final List<String> employeeType;
  final List<String> machineCondtionMetrics;

  InventoryInfo({
    required this.stages,
    required this.metrics,
    required this.conditions,
    required this.employeeType,
    required this.machineCondtionMetrics,
  });

  factory InventoryInfo.fromJson(Map<String, dynamic> json) {
    return InventoryInfo(
      stages:
          (json['stages'] as List).map((item) => Stage.fromJson(item)).toList(),
      metrics: List<String>.from(json['metrics']),
      conditions: List<String>.from(json['conditions']),
      employeeType: List<String>.from(json['employee_type']),
      machineCondtionMetrics: List<String>.from(json['machine_condition_metrics']),
    );
  }
}
