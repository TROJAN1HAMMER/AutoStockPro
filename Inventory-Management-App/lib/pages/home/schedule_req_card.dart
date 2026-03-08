part of 'main_scaffold.dart';


class ScheduleRequestCard extends StatelessWidget {
  final ScheduleRequest request;
  final WidgetRef ref;
  final VoidCallback onRequestFilled;

  const ScheduleRequestCard({
    super.key,
    required this.request,
    required this.ref,
    required this.onRequestFilled,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('MMM d, yyyy').format(DateTime.parse(request.date));
    final time = '${request.shift.startTime} - ${request.shift.endTime}';

    return Card(
      elevation: 4,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: (request.isEligible) ? () => _showConfirmationDialog(context) : null,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      request.shift.name,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildStatusChip(context),
                ],
              ),
              const SizedBox(height: 8),
              Text(date, style: Theme.of(context).textTheme.bodySmall),
              Text(time, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: request.isEligible ? Colors.green : Colors.grey,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            (request.isEligible) ? 'Eligible' : 'Not Eligible',
            style: Theme.of(context).textTheme.labelSmall!.copyWith(color: Colors.white),
          ),
          Text(
            (request.isFilled) ? 'Filled' : 'Not Filled',
            style: Theme.of(context).textTheme.labelSmall!.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Request'),
          content: const Text('Are you sure you want to fill this schedule request?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            FilledButton(
              child: const Text('Confirm'),
              onPressed: () async {
                Navigator.of(context).pop();
                await ref.read(scheduleProvider.notifier).fillScheduleRequest(request.id);
                onRequestFilled();
              },
            ),
          ],
        ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack);
      },
    );
  }
}

