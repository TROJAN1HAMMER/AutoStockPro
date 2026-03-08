part of 'schedule_page.dart';

class ScheduleCard extends ConsumerWidget {
  final ShiftSchedule shiftSchedule;
  final String selectedDate;

  const ScheduleCard({
    super.key,
    required this.shiftSchedule,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          title: Text(
            shiftSchedule.shift.name,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          subtitle: Text(
            '\n${shiftSchedule.shift.startTime} - ${shiftSchedule.shift.endTime}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
          ),
          children: [
            ...shiftSchedule.summary.map(
              (summary) => EmployeeTypeSection(
                summary: summary,
                shiftId: shiftSchedule.shift.id,
                selectedDate: selectedDate,
                scheduledEmployees:
                    shiftSchedule.scheduledEmployees![summary.employeeType] ??
                        [],
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack);
  }
}
