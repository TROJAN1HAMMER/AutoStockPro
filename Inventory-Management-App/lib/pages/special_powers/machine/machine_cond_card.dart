import 'package:app_inventory/models/machine_model.dart';
import 'package:flutter/material.dart';

class MachineConditionCard extends StatelessWidget {
  final MachineCondition condition;
  final bool isAbnormal;

  const MachineConditionCard({
    super.key,
    required this.condition,
    required this.isAbnormal,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ExpansionTile(
        title: Text(condition.machine.name),
        subtitle: Text(condition.recordedOn),
        children: [
          _buildConditionRow('Morning', condition.morningValue, condition.machine),
          _buildConditionRow('Afternoon', condition.afternoonValue, condition.machine),
          _buildConditionRow('Evening', condition.eveningValue, condition.machine),
        ],
      ),
    );
  }

  Widget _buildConditionRow(String time, int? value, Machine machine) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(time),
          if (value != null) ...[
            Text('$value ${machine.metric}'),
            Icon(
              _getIconForValue(value, machine),
              color: _getColorForValue(value, machine),
            ),
          ] else
            const Text('N/A'),
        ],
      ),
    );
  }

  IconData _getIconForValue(int value, Machine machine) {
    if (value < machine.lowerBound) return Icons.arrow_downward;
    if (value > machine.upperBound) return Icons.arrow_upward;
    return Icons.check;
  }

  Color _getColorForValue(int value, Machine machine) {
    if (value < machine.lowerBound) return Colors.blue;
    if (value > machine.upperBound) return Colors.red;
    return Colors.green;
  }
}

