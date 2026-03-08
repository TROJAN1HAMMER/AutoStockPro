import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/schedule%20model/schedule_model.dart';
import 'package:app_inventory/pages/test/test_2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ScheduleState {
  final Map<DateTime, Schedule> schedules;
  final DateTime selectedDate;
  final DateTime focusedDate;
  final bool isLoading;
  final String? error;

  ScheduleState({
    required this.schedules,
    required this.selectedDate,
    required this.focusedDate,
    this.isLoading = false,
    this.error,
  });

  ScheduleState copyWith({
    Map<DateTime, Schedule>? schedules,
    DateTime? selectedDate,
    DateTime? focusedDate,
    bool? isLoading,
    String? error,
  }) {
    return ScheduleState(
      schedules: schedules ?? this.schedules,
      selectedDate: selectedDate ?? this.selectedDate,
      focusedDate: focusedDate ?? this.focusedDate,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ScheduleNotifier extends StateNotifier<ScheduleState> {
  final ScheduleProvider _provider;

  ScheduleNotifier(this._provider)
      : super(ScheduleState(
          schedules: {},
          selectedDate: DateTime.now(),
          focusedDate: DateTime.now(),
        ));


  Future<void> initializeSchedule() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await fetchMonthSchedule(DateTime.now());
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> fetchMonthSchedule(DateTime month) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth = DateTime(month.year, month.month + 1, 0);

      for (var date = startOfMonth;
          date.isBefore(endOfMonth.add(const Duration(days: 1)));
          date = date.add(const Duration(days: 1))) {
        await fetchDaySchedule(date);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> fetchDaySchedule(DateTime date) async {
    if (state.schedules.containsKey(date)) return;
    final dateString = DateFormat('yyyy-MM-dd').format(date);
    final schedule = await _provider.fetchEmployeeSchedule(dateString);
    state = state.copyWith(
      schedules: {...state.schedules, date: schedule},
    );
  }

  void selectDate(DateTime date) async {
    state = state.copyWith(selectedDate: date);
    await fetchDaySchedule(date);
  }

  void setFocusedDate(DateTime date) {
    state = state.copyWith(focusedDate: date);
  }
}

final scheduleProviderTest = Provider<ScheduleProvider>((ref) {
  return ScheduleProvider(
    baseUrl: baseUrl,
    headersForAuth: headersForAuth,
  );
});

final scheduleStateProviderTest =
    StateNotifierProvider<ScheduleNotifier, ScheduleState>((ref) {
  final provider = ref.read(scheduleProviderTest);
  return ScheduleNotifier(provider);
});
