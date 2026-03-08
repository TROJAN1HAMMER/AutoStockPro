part of 'schedule_page.dart';

class EmployeeTypeSection extends ConsumerWidget {
  final Summary summary;
  final int shiftId;
  final String selectedDate;
  final List<ScheduledUser> scheduledEmployees;

  const EmployeeTypeSection({
    super.key,
    required this.summary,
    required this.shiftId,
    required this.selectedDate,
    required this.scheduledEmployees,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(
            summary.employeeType.capitalize(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          subtitle: Text(
            'Assigned: ${summary.assigned}/${summary.required}',
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
              color: (summary.assigned == summary.required)
                  ? Colors.green
                  : (summary.assigned / summary.required > 0.5)
                      ? Colors.orange
                      : Theme.of(context).colorScheme.error,
            ),
          ),
          trailing: summary.assigned < summary.required
              ? FilledButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                  onPressed: () => _showAvailableEmployees(context, ref),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 8),
        ...scheduledEmployees.map((employee) => EmployeeListItem(
              employee: employee,
              onDelete: () async {
                await ref
                    .read(scheduleProvider.notifier)
                    .removeEmployeeFromSchedule(employee.scheduleId, selectedDate);
              },
            )),
      ],
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.1, end: 0, duration: 300.ms);
  }

  void _showAvailableEmployees(BuildContext context, WidgetRef ref) async {
    final availableEmployees =
        await ref.read(scheduleProvider.notifier).getAvailableEmployees(
              selectedDate,
              shiftId,
              summary.employeeType,
            );
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AvailableEmployeesDialog(
          availableEmployees: availableEmployees,
          shiftId: shiftId,
          selectedDate: selectedDate,
          moreRequired: summary.assigned < summary.required,
        ),
      );
    }
  }
}
