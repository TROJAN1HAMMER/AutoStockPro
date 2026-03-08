part of 'main_scaffold.dart';

void showScheduleRequestsDialog(
    BuildContext context, List<ScheduleRequest> requests, WidgetRef ref) async {
  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ScheduleRequestsDialogContent(requests: requests, ref: ref),
      );
    },
  );
}

class ScheduleRequestsDialogContent extends StatefulWidget {
  final List<ScheduleRequest> requests;
  final WidgetRef ref;

  const ScheduleRequestsDialogContent(
      {super.key, required this.requests, required this.ref});

  @override
  ScheduleRequestsDialogContentState createState() =>
      ScheduleRequestsDialogContentState();
}

class ScheduleRequestsDialogContentState
    extends State<ScheduleRequestsDialogContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
        maxWidth: MediaQuery.of(context).size.width * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Schedule Management',
            style: Theme.of(context)
                .textTheme
                .titleLarge!
                .copyWith(fontWeight: FontWeight.bold),
          ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Requests'),
              Tab(text: 'Cancellations'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRequestsList(),
                _buildCancellationsList(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Close'),
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 500.ms)
              .scale(begin: const Offset(-0.8, -0.8), end: const Offset(1, 1)),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    return (widget.requests.isNotEmpty)
        ? ListView.builder(
            itemCount: widget.requests.length,
            itemBuilder: (context, index) {
              return ScheduleRequestCard(
                request: widget.requests[index],
                ref: widget.ref,
                onRequestFilled: () {
                  widget.ref
                      .read(scheduleProvider.notifier)
                      .fetchScheduleRequests();
                },
              ).animate().fadeIn(duration: 250.ms).slideX(
                    begin: -0.2,
                    end: 0,
                  );
            },
          )
        : const Center(child: Text('No requests'));
  }

  Widget _buildCancellationsList() {
    return Consumer(
      builder: (context, ref, child) {
        final cancellationsAsyncValue = ref.watch(pastCancellationsProvider);
        return cancellationsAsyncValue.when(
          data: (cancellations) => (cancellations.isNotEmpty)
              ? ListView.builder(
                  itemCount: cancellations.length,
                  itemBuilder: (context, index) {
                    print(
                        '<><><><<><<><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>');
                    print(cancellations);
                    return CancellationCard(cancellation: cancellations[index])
                        .animate()
                        .fadeIn(delay: (5 * index).ms, duration: 250.ms)
                        .slideX(begin: 0.2, end: 0);
                  },
                )
              : const Center(
                  child: Text('No cancellations'),
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        );
      },
    );
  }
}

class CancellationCard extends StatelessWidget {
  final Cancellation cancellation;

  const CancellationCard({super.key, required this.cancellation});

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('MMM d, yyyy')
        .format(DateTime.parse(cancellation.schedule.assignedOn));
    final time =
        '${cancellation.schedule.shift.startTime} - ${cancellation.schedule.shift.endTime}';

    return Card(
      elevation: 4,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 8),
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
                    cancellation.schedule.shift.name,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                _buildStatusChip(context),
              ],
            ),
            const SizedBox(height: 8),
            Text(date, style: Theme.of(context).textTheme.bodySmall),
            Text(time, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text('Reason: ${cancellation.reason}',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (cancellation.isApproved == null) ? Colors.green : Colors.orange,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        (cancellation.isApproved == null) ? 'Approved' : 'Pending',
        style: Theme.of(context)
            .textTheme
            .labelSmall!
            .copyWith(color: Colors.white),
      ),
    );
  }
}
