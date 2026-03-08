part of 'machine_page.dart';

class MachineCard extends ConsumerWidget {
  final Machine machine;
  final VoidCallback onDelete;

  const MachineCard({
    super.key,
    required this.machine,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);
    return permissions.when(
      data: (permission) {
        return InkWell(
          onTap: () {
            _showRecordDialog(context);
          },
          child: Card(
            color: Theme.of(context).cardColor,
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        machine.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (permission['machine']['can_delete'])
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'delete') {
                              _confirmDelete(context);
                            } else if (value == 'record') {
                              _showRecordDialog(context);
                            }
                          },
                          itemBuilder: (BuildContext context) =>
                              <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(Icons.delete, size: 20),
                                  Text('Delete'),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'record',
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  Text('Record'),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                      'Upper Bound', '${machine.upperBound} ${machine.metric}'),
                  _buildInfoRow(
                      'Lower Bound', '${machine.lowerBound} ${machine.metric}'),
                  _buildInfoRow('Normal Level',
                      '${machine.normalLevel} ${machine.metric}'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (machine.normalLevel - machine.lowerBound) /
                        (machine.upperBound - machine.lowerBound),
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getColorForLevel(machine.normalLevel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      error: (error, stackTrace) =>
          const ProviderParams(error: 'Failed to load permission'),
      loading: () => const ProviderParams(),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Color _getColorForLevel(int level) {
    if (level < machine.lowerBound) {
      return Colors.blue;
    } else if (level > machine.upperBound) {
      return Colors.red;
    } else {
      return Colors.green;
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this machine?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onDelete();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showRecordDialog(BuildContext context) {
    final TextEditingController valueController = TextEditingController();
    String selectedTime = "morning";

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Record Machine Condition'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: valueController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Value',
                      ),
                    ),
                    const SizedBox(height: 16),
                    RadioListTile<String>(
                      title: const Text('Morning'),
                      value: 'morning',
                      groupValue: selectedTime,
                      onChanged: (value) {
                        setState(() {
                          selectedTime = value!;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('Afternoon'),
                      value: 'afternoon',
                      groupValue: selectedTime,
                      onChanged: (value) {
                        setState(() {
                          selectedTime = value!;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('Evening'),
                      value: 'evening',
                      groupValue: selectedTime,
                      onChanged: (value) {
                        setState(() {
                          selectedTime = value!;
                        });
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final int? enteredValue = int.tryParse(valueController.text);
                if (enteredValue == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.transparent,
                      content: AnimatedSnackBarContent(
                          message: 'Enter valid integer', isSuccess: false),
                    ),
                  );
                  return;
                }

                try {
                  await MachineService.updateMachineCondition(
                    machine.id,
                    selectedTime,
                    enteredValue,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.transparent,
                        content: AnimatedSnackBarContent(
                            message: 'Record Updated!', isSuccess: true),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.transparent,
                        content: AnimatedSnackBarContent(
                            message: 'Failed to update: $e', isSuccess: false),
                      ),
                    );
                  }
                }
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }
}
