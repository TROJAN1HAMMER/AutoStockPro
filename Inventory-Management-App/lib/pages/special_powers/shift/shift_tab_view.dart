part of 'shift_page.dart';

class ShiftTabView extends StatelessWidget {
  final List<Shift> shifts;

  const ShiftTabView({super.key, required this.shifts});

  @override
  Widget build(BuildContext context) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    return DefaultTabController(
      length: days.length,
      child: Column(
        children: [
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              indicatorColor: Theme.of(context).colorScheme.primary,
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              labelPadding: const EdgeInsets.symmetric(horizontal: 1),
              tabs: days.map((day) => Tab(text: day.substring(0,3))).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: days.map((day) {
                final dayShifts = shifts.where((shift) => shift.day == day).toList();
                return ShiftList(shifts: dayShifts);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class ShiftList extends ConsumerWidget {
  final List<Shift> shifts;

  const ShiftList({super.key, required this.shifts});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: shifts.isEmpty
          ? const Center(child: Text('No shifts for this day'))
          : ListView.builder(
              itemCount: shifts.length,
              itemBuilder: (context, index) {
                final shift = shifts[index];
                return ShiftCard(
                  shift: shift,
                  onDelete: () => ref.read(shiftsProvider.notifier).deleteShift(shift.id),
                );
              },
            ),
    );
  }
}
