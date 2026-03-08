part of 'emp_schedule.dart';

class DailyScheduleItem extends StatelessWidget {
  final DailySchedule dailySchedule;

  const DailyScheduleItem({super.key, required this.dailySchedule});

  @override
  Widget build(BuildContext context) {
    final hasShifts = dailySchedule.shifts.isNotEmpty;
    final isToday = dailySchedule.date.day == DateTime.now().day &&
        dailySchedule.date.month == DateTime.now().month &&
        dailySchedule.date.year == DateTime.now().year;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Row(
          children: [
            Text(
              DateFormat('EEEE, MMM d').format(dailySchedule.date),
              style: TextStyle(
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: isToday ? Theme.of(context).colorScheme.primary : null,
              ),
            ),
            if (hasShifts) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Scheduled',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
        children: hasShifts
            ? dailySchedule.shifts
                .map((shift) => ShiftItem(shift: shift))
                .toList()
            : [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No shifts scheduled',
                    style: TextStyle(
                        color: Colors.grey[600], fontStyle: FontStyle.italic),
                  ),
                )
              ],
      ),
    );
  }
}
