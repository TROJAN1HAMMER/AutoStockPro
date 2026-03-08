import 'package:collection/collection.dart';
import 'package:app_inventory/models/pay_model.dart';
import 'package:app_inventory/pages/common_schedule/emp_schedule.dart';
import 'package:app_inventory/pages/test/test_provider.dart';
import 'package:app_inventory/providers/pay_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class ScheduleCalendar extends ConsumerStatefulWidget {
  const ScheduleCalendar({super.key});

  @override
  ConsumerState<ScheduleCalendar> createState() => _ScheduleCalendarState();
}

class _ScheduleCalendarState extends ConsumerState<ScheduleCalendar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scheduleStateProviderTest.notifier).initializeSchedule();
      ref.refresh(employeeEarningProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scheduleStateProviderTest);
    final notifier = ref.read(scheduleStateProviderTest.notifier);
    final earningsAsync = ref.watch(employeeEarningProvider);

    final isLoading = state.isLoading || earningsAsync.isLoading;
    final error = state.error ?? earningsAsync.error?.toString();

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
          child: Text(
        'Error: $error',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ));
    }

    // Extract earnings data
    final earnings = earningsAsync.value;
    final earningDates = earnings?.dailyDetails
            .map((d) => DateTime.parse('${d.date}T00:00:00Z'))
            .toSet() ??
        {};

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(8.0),
          elevation: 4,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: TableCalendar(
              headerStyle: const HeaderStyle(
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2025, 12, 31),
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
              focusedDay: state.focusedDate,
              selectedDayPredicate: (day) => isSameDay(state.selectedDate, day),
              calendarFormat: CalendarFormat.month,
              startingDayOfWeek: StartingDayOfWeek.sunday,
              calendarStyle: CalendarStyle(
                todayDecoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              onDaySelected: (selectedDay, focusedDay) {
                notifier.selectDate(selectedDay);
                notifier.setFocusedDate(focusedDay);
              },
              onPageChanged: (focusedDay) {
                notifier.setFocusedDate(focusedDay);
                notifier.fetchMonthSchedule(focusedDay);
              },
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  final schedule = state.schedules[date];
                  final hasSchedule =
                      schedule != null && schedule.shifts.isNotEmpty;

                  final dateUtc = date.toUtc();
                  final hasEarnings = earningDates.any((eDate) =>
                      eDate.year == dateUtc.year &&
                      eDate.month == dateUtc.month &&
                      eDate.day == dateUtc.day);
                  if (hasSchedule || hasEarnings) {
                    return Positioned(
                      bottom: 1,
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                        ),
                        width: 8,
                        height: 8,
                      ),
                    );
                  }
                  return null;
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          DateFormat('EEEE, MMMM d, yyyy').format(state.selectedDate),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (state.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (state.error != null)
          Center(
            child: Text(
              'Error: ${state.error}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          )
        else
          _buildDaySchedule(context, state, earnings),
      ],
    );
  }

  Widget _buildDaySchedule(
    BuildContext context,
    ScheduleState state,
    EmployeeEarning? earnings,
  ) {
    final selectedDate = state.selectedDate;
    final schedule = state.schedules[selectedDate];
    final hasShifts = schedule != null && schedule.shifts.isNotEmpty;

    DailyDetail? dailyDetail;
    if (earnings != null) {
      final selectedDateUtc = selectedDate.toUtc();
      dailyDetail = earnings.dailyDetails.firstWhereOrNull(
        (d) {
          final dDate = DateTime.parse('${d.date}T00:00:00Z');
          return dDate.year == selectedDateUtc.year &&
              dDate.month == selectedDateUtc.month &&
              dDate.day == selectedDateUtc.day;
        },
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Today\'s Schedule'),
            ),
            const Divider(),
            if (hasShifts)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: schedule.shifts.length,
                itemBuilder: (context, index) =>
                    ShiftItem(shift: schedule.shifts[index]),
              ),
            if (!hasShifts && dailyDetail == null)
              const Center(
                  child: Column(
                children: [
                  SizedBox(height: 20),
                  Text('No schedule for this date'),
                  SizedBox(height: 20)
                ],
              )),
            if (dailyDetail != null) ...[
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Earnings'),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.timer,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Text('Hours: ${dailyDetail.hours.toStringAsFixed(1)}'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.monetization_on_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Text('Pay: \$${dailyDetail.pay.toStringAsFixed(2)}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
