part of 'schedule_page.dart';

class AvailableEmployeesDialog extends ConsumerWidget {
  final List<UserProfile> availableEmployees;
  final int shiftId;
  final String selectedDate;
  final bool moreRequired;

  const AvailableEmployeesDialog({
    super.key,
    required this.availableEmployees,
    required this.shiftId,
    required this.selectedDate,
    this.moreRequired = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      title: const Text('Available Employees'),
      content: SizedBox(
        width: double.maxFinite,
        child: (availableEmployees.isEmpty)
            ? const Text('No available employees')
            : ListView.separated(
                shrinkWrap: true,
                itemCount: availableEmployees.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 2.5),
                itemBuilder: (context, index) {
                  final employee = availableEmployees[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(employee.profilePhoto!),
                    ),
                    title: Text('${employee.firstName} ${employee.lastName}'),
                    subtitle: Text(employee.employeeType!.capitalize()),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () =>
                          _addEmployeeToSchedule(context, ref, employee),
                    ),
                  );
                },
              ),
      ),
      actions: [
        if (moreRequired && availableEmployees.isNotEmpty)
          TextButton(
            onPressed: () async {
              await ref.read(scheduleProvider.notifier).sendScheduleRequest(
                  selectedDate, shiftId, availableEmployees[0].employeeType!);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: AnimatedSnackBarContent(
                        message: 'Request sent', isSuccess: true),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                  ),
                );
              }
            },
            child: const Text('Send Request'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  void _addEmployeeToSchedule(
      BuildContext context, WidgetRef ref, UserProfile employee) async {
    await ref.read(scheduleProvider.notifier).addEmployeeToSchedule(
          selectedDate,
          shiftId,
          employee.id.toInt(),
        );
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
