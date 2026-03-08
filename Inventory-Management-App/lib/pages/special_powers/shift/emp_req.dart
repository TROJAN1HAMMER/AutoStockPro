part of 'shift_page.dart';


class EmployeeRequirementList extends StatelessWidget {
  final List<EmployeeRequirement> requirements;
  final int shiftId;

  const EmployeeRequirementList({super.key, required this.requirements, required this.shiftId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Employee Requirements',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 8),
          ...requirements.map((req) => EmployeeRequirementItem(requirement: req, shiftId: shiftId)),
        ],
      ),
    );
  }
}

class EmployeeRequirementItem extends ConsumerWidget {
  final EmployeeRequirement requirement;
  final int shiftId;

  const EmployeeRequirementItem({super.key, required this.requirement, required this.shiftId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              toTitleCase(requirement.employeeType),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIconButton(
                context,
                Icons.remove,
                () => _updateCount(ref, requirement.count - 1),
                Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 16),
              AnimatedCount(count: requirement.count),
              const SizedBox(width: 16),
              _buildIconButton(
                context,
                Icons.add,
                () => _updateCount(ref, requirement.count + 1),
                Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(BuildContext context, IconData icon, VoidCallback onPressed, Color color) {
    return Container(
      height: 35,
      width: 35,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.1),
      ),
      child: IconButton(
        icon: Icon(icon, size: 12),
        onPressed: onPressed,
        color: color,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
      ),
    );
  }

  void _updateCount(WidgetRef ref, int newCount) {
    if (newCount >= 0) {
      ref.read(employeeRequirementProvider(shiftId).notifier).updateRequirement(requirement.id, newCount);
    }
  }

  String toTitleCase(String text) {
    return text.split(' ').map((word) => word.capitalize()).join(' ');
  }
}

