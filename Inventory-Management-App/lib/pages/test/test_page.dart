import 'package:app_inventory/pages/test/test_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EmployeeScheduleScreen extends ConsumerWidget {
  const EmployeeScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ScheduleCalendar(),
            ],
          ),
        ),
      ),
    );
  }
}
