part of 'schedule_page.dart';

class EmployeeListItem extends StatelessWidget {
  final ScheduledUser employee;
  final VoidCallback onDelete;

  const EmployeeListItem({
    super.key,
    required this.employee,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(employee.profilePhoto),
        ),
        title: Text(
          '${employee.firstName} ${employee.lastName}',
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
          color: Theme.of(context).colorScheme.error,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        expandedAlignment: Alignment.topLeft,
        children: <Widget>[
          Row(
            children: [
              SizedBox(width: MediaQuery.of(context).size.width*0.1875),
              Text(
                'Week Hours: ${employee.thisWeekWorkingHours.toString()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              SizedBox(width: MediaQuery.of(context).size.width*0.1875),
              Text(
                "Pay: ${employee.pay.toString()}",
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
        // ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.1, end: 0, duration: 300.ms);
  }
}
