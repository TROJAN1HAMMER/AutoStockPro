import 'package:app_inventory/models/shift_model.dart';
import 'package:app_inventory/providers/shift_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

part 'animated_count.dart';
part 'emp_req.dart';
part 'shift_tab_view.dart';
part 'shift_card.dart';
part 'add_shift_dialog.dart';

class ShiftPage extends ConsumerWidget {
  const ShiftPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shiftsAsyncValue = ref.watch(shiftsProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Shift'),
      body: shiftsAsyncValue.when(
        data: (shifts) => ShiftTabView(shifts: shifts),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddShiftDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddShiftDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AddShiftDialog(
        onAdd: (shift) {
          ref.read(shiftsProvider.notifier).addShift(shift);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}


