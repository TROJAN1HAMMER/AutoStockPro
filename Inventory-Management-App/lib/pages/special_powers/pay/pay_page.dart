import 'dart:convert';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/pay_model.dart';
import 'package:app_inventory/providers/pay_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

part 'edit_pay.dart';
part 'pay_service.dart';
part 'pay_card.dart';

class PayPage extends ConsumerStatefulWidget {
  const PayPage({super.key});

  @override
  ConsumerState<PayPage> createState() => _PayPageState();
}

class _PayPageState extends ConsumerState<PayPage> {
  int? editingIndex;

  @override
  Widget build(BuildContext context) {
    final employeePayAsync = ref.watch(employeePayProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Pay'),
      body: employeePayAsync.when(
        data: (employeePayList) => ListView.builder(
          itemCount: employeePayList.length,
          itemBuilder: (context, index) {
            final employee = employeePayList[index];
            return EmployeePayCard(
              key: ValueKey(employee.id),
              employee: employee,
              isEditing: editingIndex == index,
              onEditPressed: () => setState(() => editingIndex = index),
              onCancelPressed: () => setState(() => editingIndex = null),
              onSavePressed: (pay, overtime) async {
                try {
                  await PayService.updateEmployeePay(employee.id, pay, overtime);
                  ref.refresh(employeePayProvider);
                  setState(() => editingIndex = null);
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update: $error')),
                    );
                  }
                }
              },
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

