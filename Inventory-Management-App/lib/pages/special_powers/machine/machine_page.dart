import 'package:app_inventory/models/machine_model.dart';
import 'package:app_inventory/providers/init_provider.dart';
import 'package:app_inventory/providers/machine_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:app_inventory/widgets/provider_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'machine_service.dart';

part 'add_machine_card.dart';
part 'machine_card.dart';

class MachinePage extends ConsumerStatefulWidget {
  const MachinePage({super.key});

  @override
  MachineListScreenState createState() => MachineListScreenState();
}

class MachineListScreenState extends ConsumerState<MachinePage> {
  List<Machine> _machines = [];
  bool _isAddingMachine = false;

  @override
  Widget build(BuildContext context) {
    final machinesAsyncValue = ref.watch(machineProvider);
    final permissionsAsyncValue = ref.watch(permissionsProvider);

    return permissionsAsyncValue.when(
      data: (permission) {
        bool empfourthNavButton = !permission['shift']['can_read'] && permission['machine']['can_read'];
        return Scaffold(
          appBar: (!empfourthNavButton) ? const CustomAppBar(title: 'Machine') : null,
          body: machinesAsyncValue.when(
            data: (machines) {
              _machines = machines;
              return _buildMachineList();
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error: $error')),
          ),
          floatingActionButton: (permission['machine']['can_create']) ? FloatingActionButton(
            onPressed: () {
              setState(() {
                _isAddingMachine = true;
              });
            },
            child: const Icon(Icons.add),
          ) : null,
        );
      },
      error: (error, stackTrace) =>
          const ProviderParams(error: 'Failed to load machines'),
      loading: () => const ProviderParams(),
    );
  }

  Widget _buildMachineList() {
    return ListView.builder(
      itemCount: _isAddingMachine ? _machines.length + 1 : _machines.length,
      itemBuilder: (context, index) {
        if (_isAddingMachine && index == 0) {
          return AddMachineCard(
            onAdd: (newMachine) async {
              try {
                final addedMachine =
                    await MachineService.addMachine(newMachine);
                setState(() {
                  _machines.insert(0, addedMachine);
                  _isAddingMachine = false;
                });
                ref.refresh(machineProvider);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to add machine: $e')),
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
        final machine = _machines[_isAddingMachine ? index - 1 : index];
        return MachineCard(
          machine: machine,
          onDelete: () => _deleteMachine(machine),
        );
      },
    );
  }

  void _deleteMachine(Machine machine) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    setState(() {
      _machines.remove(machine);
    });

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text('Deleting ${machine.name}...'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Theme.of(context).colorScheme.primary,
          onPressed: () {
            setState(() {
              _machines.add(machine);
            });
            scaffoldMessenger.hideCurrentSnackBar();
          },
        ),
        duration: const Duration(seconds: 5),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (_machines.contains(machine)) return;
      MachineService.deleteMachine(machine.id).then((_) {
        ref.refresh(machineProvider);
      }).catchError((error) {
        setState(() {
          _machines.add(machine);
        });
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Failed to delete machine: $error')),
        );
      });
    });
  }
}
