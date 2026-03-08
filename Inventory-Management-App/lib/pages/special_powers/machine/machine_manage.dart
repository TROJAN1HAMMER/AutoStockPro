import 'package:app_inventory/models/machine_model.dart';
import 'package:app_inventory/pages/special_powers/machine/machine_cond_card.dart';
import 'package:app_inventory/pages/special_powers/machine/machine_page.dart';
import 'package:app_inventory/pages/special_powers/machine/machine_service.dart';
import 'package:app_inventory/providers/machine_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MachineManagementPage extends ConsumerStatefulWidget {
  const MachineManagementPage({super.key});

  @override
  MachineManagementPageState createState() => MachineManagementPageState();
}

class MachineManagementPageState extends ConsumerState<MachineManagementPage>
    with SingleTickerProviderStateMixin {
  bool _isAddingMachine = false;
  DateTime selectedDate = DateTime.now();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final machinesAsyncValue = ref.watch(machineProvider);
    final machineConditionsAsyncValue = ref.watch(machineConditionProvider(
        DateFormat('yyyy-MM-dd').format(selectedDate)));
    final abnormalMachineConditionsAsyncValue =
        ref.watch(abnormalMachineConditionProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Machine Management'),
      body: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Machines'),
              Tab(text: 'Conditions'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildMachineList(machinesAsyncValue),
            _buildMachineConditions(machineConditionsAsyncValue,
                abnormalMachineConditionsAsyncValue),
          ],
        ),
      ),
      floatingActionButton: Visibility(
        visible: _tabController.index == 0,
        child: FloatingActionButton(
          onPressed: () {
            setState(() {
              _isAddingMachine = true;
            });
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildMachineList(AsyncValue<List<Machine>> machinesAsyncValue) {
    return machinesAsyncValue.when(
      data: (machines) {
        return ListView.builder(
          itemCount: _isAddingMachine ? machines.length + 1 : machines.length,
          itemBuilder: (context, index) {
            if (_isAddingMachine && index == 0) {
              return AddMachineCard(
                onAdd: (newMachine) async {
                  try {
                    await MachineService.addMachine(newMachine);
                    ref.invalidate(machineProvider); // Refresh the machine list
                    setState(() {
                      _isAddingMachine = false;
                    });
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error adding machine: $e')),
                      );
                    }
                  }
                },
                onCancel: () {
                  setState(() {
                    _isAddingMachine = false;
                  });
                },
              );
            }
            final machine = machines[_isAddingMachine ? index - 1 : index];
            return MachineCard(
              machine: machine,
              onDelete: () async {
                try {
                  await MachineService.deleteMachine(machine.id);
                  ref.invalidate(machineProvider);
                  ref.refresh(machineProvider);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting machine: $e')),
                    );
                  }
                }
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildMachineConditions(
    AsyncValue<List<MachineCondition>> machineConditionsAsyncValue,
    AsyncValue<List<MachineCondition>> abnormalMachineConditionsAsyncValue,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          children: [
            _buildDateSelector(),
            machineConditionsAsyncValue.when(
              data: (conditions) => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: conditions.length,
                itemBuilder: (context, index) => conditions.isEmpty
                    ? const Center(
                        child: Text('No Data'),
                      )
                    : MachineConditionCard(
                        condition: conditions[index],
                        isAbnormal: false,
                      ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
            const SizedBox(height: 20),
            const Text('Abnormal Conditions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            abnormalMachineConditionsAsyncValue.when(
              data: (conditions) => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: conditions.length,
                itemBuilder: (context, index) => MachineConditionCard(
                  condition: conditions[index],
                  isAbnormal: true,
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat('MMMM d, yyyy').format(selectedDate),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
    ).animate().fadeIn().slideX();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      ref.invalidate(machineConditionProvider(
          DateFormat('yyyy-MM-dd').format(selectedDate)));
    }
  }
}
