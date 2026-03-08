part of 'schedule_page.dart';

class CancellationRequestsPage extends ConsumerStatefulWidget {
  const CancellationRequestsPage({super.key});

  @override
  ConsumerState<CancellationRequestsPage> createState() =>
      _CancellationRequestsPageState();
}

class _CancellationRequestsPageState
    extends ConsumerState<CancellationRequestsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scheduleProvider.notifier).fetchReceivedCancellations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cancellationsAsyncValue = ref.watch(receivedCancellationsProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: "Cancellation Requests"),
      body: cancellationsAsyncValue.when(
        data: (cancellations) => cancellations.isNotEmpty
            ? _buildCancellationsList(cancellations)
            : const Center(
                child: Text("No cancellation requests"),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildCancellationsList(List<Cancellation> cancellations) {
    return ListView.builder(
      itemCount: cancellations.length,
      itemBuilder: (context, index) {
        final cancellation = cancellations[index];
        return cancellations.isEmpty
            ? CancellationRequestCard(
                cancellation: cancellation,
                onApprove: () => _handleApproval(cancellation, true),
                onReject: () => _handleApproval(cancellation, false),
              )
                .animate()
                .fadeIn(duration: 300.ms, delay: (50 * index).ms)
                .slideY(begin: 0.1, end: 0, duration: 300.ms)
            : const Center(child: Text("No cancellation requests"));
      },
    );
  }

  void _handleApproval(Cancellation cancellation, bool isApproved) async {
    try {
      await ref.read(scheduleProvider.notifier).updateCancellationRequest(
            cancellation.id,
            isApproved,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isApproved ? 'Request approved' : 'Request rejected'),
            backgroundColor: isApproved ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: AnimatedSnackBarContent(
              message: 'Internal Error',
              isSuccess: false,
            ),
            backgroundColor: Colors.transparent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class CancellationRequestCard extends StatelessWidget {
  final Cancellation cancellation;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const CancellationRequestCard({
    super.key,
    required this.cancellation,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(
                      cancellation.schedule.employee.profilePhoto!),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${cancellation.schedule.employee.firstName} ${cancellation.schedule.employee.lastName}',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cancellation.schedule.employee.employeeType ??
                            'Employee',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      _buildStatusChip(context),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(context, Icons.work, 'Shift',
                '${cancellation.schedule.shift.name} (${cancellation.schedule.shift.startTime} - ${cancellation.schedule.shift.endTime})'),
            const SizedBox(height: 8),
            _buildInfoRow(
                context,
                Icons.calendar_today,
                'Date',
                DateFormat('EEEE, MMMM d, y')
                    .format(DateTime.parse(cancellation.schedule.assignedOn))),
            const SizedBox(height: 8),
            _buildInfoRow(
                context,
                Icons.access_time,
                'Requested',
                DateFormat('MMM d, y HH:mm')
                    .format(DateTime.parse(cancellation.requestedAt))),
            const SizedBox(height: 16),
            Text(
              'Reason for Cancellation:',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              cancellation.reason,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: onReject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade100,
                    foregroundColor: Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.close),
                  label: const Text('Reject'),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade100,
                    foregroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Approve'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color chipColor;
    String statusText;

    if (cancellation.isApproved == null) {
      chipColor = Colors.orange;
      statusText = 'Pending';
    } else if (cancellation.isApproved!) {
      chipColor = Colors.green;
      statusText = 'Approved';
    } else {
      chipColor = Colors.red;
      statusText = 'Rejected';
    }

    return Chip(
      label: Text(statusText),
      backgroundColor: chipColor.withOpacity(0.1),
      labelStyle: TextStyle(color: chipColor, fontWeight: FontWeight.bold),
    );
  }
}
