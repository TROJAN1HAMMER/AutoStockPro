import 'package:app_inventory/models/profile_model.dart';
import 'package:app_inventory/models/schedule%20model/cancellation.dart';
import 'package:app_inventory/models/schedule%20model/schedule_model.dart';
import 'package:app_inventory/providers/schedule_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

part 'date_selector.dart';
part 'emp_list.dart';
part 'schedule_card.dart';
part 'summary.dart';
part 'avail_emp_dialog.dart';
part 'emp_type_sect.dart';
part 'cancel_req.dart';

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  late String selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scheduleProvider.notifier).getSchedule(selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheduleState = ref.watch(scheduleProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Schedule',
        actions: [
          IconButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => const CancellationRequestsPage()));
              },
              icon: const Icon(Icons.info)),
        ],
      ),
      body: Column(
        children: [
          DateSelector(
            selectedDate: selectedDate,
            onDateChanged: (newDate) {
              setState(() {
                selectedDate = newDate;
              });
              ref.read(scheduleProvider.notifier).getSchedule(newDate);
            },
          ),
          const SizedBox(height: 15),
          Expanded(
            child: scheduleState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                        'Something went wrong. Please try again later. ${error.toString()}'),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(scheduleProvider.notifier)
                            .getSchedule(selectedDate);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (schedule) {
                if (schedule.shifts.isEmpty) {
                  return const Center(
                    child: Text('No schedules available for this date.'),
                  );
                }
                return ListView.builder(
                  itemCount: schedule.shifts.length,
                  itemBuilder: (context, index) {
                    final shiftSchedule = schedule.shifts[index];
                    return ScheduleCard(
                      shiftSchedule: shiftSchedule,
                      selectedDate: selectedDate,
                    )
                        .animate()
                        .fadeIn(duration: 300.ms, delay: (50 * index).ms)
                        .slideY(begin: 0.1, end: 0, duration: 300.ms);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: scheduleState.when(
        data: (schedule) {
          if (schedule.shifts.isEmpty) {
            return FloatingActionButton(
              onPressed: () {
                ref
                    .read(scheduleProvider.notifier)
                    .createDefaultSchedule(selectedDate);
              },
              tooltip: 'Create Default Schedule',
              child: const Icon(Icons.add),
            );
          } else {
            return FloatingActionButton(
              onPressed: () {
                ref
                    .read(scheduleProvider.notifier)
                    .removeSchedule(selectedDate);
              },
              tooltip: 'Delete Schedule',
              child: const Icon(Icons.delete),
            );
          }
        },
        loading: () => const SizedBox.shrink(),
        error: (error, _) => FloatingActionButton(
          onPressed: () {
            ref.read(scheduleProvider.notifier).getSchedule(selectedDate);
          },
          tooltip: 'Retry',
          child: const Icon(Icons.refresh),
        ),
      ),
    );
  }
}
