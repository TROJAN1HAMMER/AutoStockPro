import 'package:app_inventory/models/schedule%20model/weekly_schedule.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:app_inventory/models/schedule%20model/schedule_model.dart';
import 'package:app_inventory/providers/schedule_provider.dart';

part 'daily_schedule_item.dart';
part 'shift_item.dart';
part 'weekly_schedule_card.dart';

class EmployeeWeeklySchedule extends ConsumerStatefulWidget {
  const EmployeeWeeklySchedule({super.key});

  @override
  EmployeeWeeklyScheduleState createState() => EmployeeWeeklyScheduleState();
}

class EmployeeWeeklyScheduleState
    extends ConsumerState<EmployeeWeeklySchedule> {
  final ScrollController _scrollController = ScrollController();
  List<WeeklySchedule> _weeks = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialWeeks();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadNextWeek();
    } else if (_scrollController.position.pixels ==
        _scrollController.position.minScrollExtent) {
      _loadPreviousWeek();
    }
  }

  Future<void> _loadInitialWeeks() async {
    setState(() {
      _isLoading = true;
    });
    final currentWeek = await _fetchWeekSchedule(DateTime.now());
    final nextWeek =
        await _fetchWeekSchedule(DateTime.now().add(const Duration(days: 7)));
    setState(() {
      _weeks = [currentWeek, nextWeek];
      _isLoading = false;
    });
  }

  Future<void> _loadNextWeek() async {
    if (_isLoadingMore) return;
    setState(() {
      _isLoadingMore = true;
    });
    final nextWeekStart = _weeks.last.weekStart.add(const Duration(days: 7));
    final nextWeek = await _fetchWeekSchedule(nextWeekStart);
    setState(() {
      _weeks.add(nextWeek);
      _isLoadingMore = false;
    });
  }

  Future<void> _loadPreviousWeek() async {
    if (_isLoadingMore) return;
    setState(() {
      _isLoadingMore = true;
    });
    final previousWeekStart =
        _weeks.first.weekStart.subtract(const Duration(days: 7));
    final previousWeek = await _fetchWeekSchedule(previousWeekStart);
    setState(() {
      _weeks.insert(0, previousWeek);
      _isLoadingMore = false;
    });
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  Future<WeeklySchedule> _fetchWeekSchedule(DateTime weekStart) async {
    final days = <DailySchedule>[];
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final scheduleData = await ref
          .read(scheduleProvider.notifier)
          .fetchEmployeeSchedule(dateString);
      days.add(DailySchedule(date: date, shifts: scheduleData.shifts));
    }
    return WeeklySchedule(weekStart: weekStart, days: days);
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadPreviousWeek,
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _weeks.length + 2,
              itemBuilder: (context, index) {
                if (index == 0 || index == _weeks.length + 1) {
                  return _buildLoadingIndicator();
                }
                return WeeklyScheduleCard(weeklySchedule: _weeks[index - 1]);
              },
            ),
          );
  }

  Widget _buildLoadingIndicator() {
    return _isLoadingMore
        ? const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          )
        : const SizedBox(height: 16);
  }
}