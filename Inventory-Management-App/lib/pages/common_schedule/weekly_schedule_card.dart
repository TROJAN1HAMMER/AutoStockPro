part of 'emp_schedule.dart';

class WeeklyScheduleCard extends StatelessWidget {
  final WeeklySchedule weeklySchedule;

  const WeeklyScheduleCard({super.key, required this.weeklySchedule});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text(
              'Week of ${DateFormat('MMMM d, yyyy').format(weeklySchedule.weekStart)}',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.titleMedium!.fontSize,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimary
              ),
            ),
          ),
          ...weeklySchedule.days
              .map((day) => DailyScheduleItem(dailySchedule: day)),
        ],
      ),
    );
  }
}