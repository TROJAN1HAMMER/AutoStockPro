part of 'emp_schedule.dart';

class ShiftItem extends ConsumerWidget {
  final ShiftSchedule shift;

  const ShiftItem({super.key, required this.shift});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.food_bank_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shift.shift.name,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${shift.shift.startTime} - ${shift.shift.endTime}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showCancellationDialog(context, ref),
            icon: const Icon(
              Icons.cancel_outlined,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _showCancellationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String reason = '';
        return AlertDialog(
          title: Text('Apply for Cancellation', style: TextStyle(
            fontSize: Theme.of(context).textTheme.titleLarge!.fontSize,
          ),),
          content: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: TextField(
              maxLines: 5,
              onChanged: (value) => reason = value,
              decoration: const InputDecoration(
                  hintText: "Enter reason for cancellation"),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            FilledButton(
              child: const Text('Apply'),
              onPressed: () async {
                if (reason.isNotEmpty) {
                  try {
                    // print('<><><><<><<><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>');
                    print(shift.shift.id.toString() + reason);
                    await ref
                        .read(scheduleProvider.notifier)
                        .applyCancellation(shift.shift.id, reason);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: AnimatedSnackBarContent(
                              message: 'Request submitted', isSuccess: true),
                          elevation: 0,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Failed to submit cancellation request: $e')),
                      );
                    }
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}
