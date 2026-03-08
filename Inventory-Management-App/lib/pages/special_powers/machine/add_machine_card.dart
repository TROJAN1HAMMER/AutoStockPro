part of 'machine_page.dart';

class AddMachineCard extends ConsumerStatefulWidget {
  final Function(Machine) onAdd;
  final VoidCallback onCancel;

  const AddMachineCard({super.key, required this.onAdd, required this.onCancel});

  @override
  AddMachineCardState createState() => AddMachineCardState();
}

class AddMachineCardState extends ConsumerState<AddMachineCard> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedMetric;
  int _upperBound = 0;
  int _lowerBound = 0;
  int _normalLevel = 0;

  @override
  Widget build(BuildContext context) {
    final inventoryInfoAsyncValue = ref.watch(inventoryInfoProvider);

    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (value) => value!.isEmpty ? 'Please enter a name' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: inventoryInfoAsyncValue.when(
                      data: (inventoryInfo) {
                        final metrics = (inventoryInfo['machine_condition_metrics'] as List<dynamic>).cast<String>();
                        return DropdownButtonFormField<String>(
                          value: _selectedMetric,
                          decoration: const InputDecoration(labelText: 'Metric'),
                          items: metrics.map((String metric) {
                            return DropdownMenuItem<String>(
                              value: metric,
                              child: Text(metric),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedMetric = newValue;
                            });
                          },
                          validator: (value) => value == null ? 'Please select a metric' : null,
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (_, __) => const Text('Failed to load metrics'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildNumberInput('Upper Bound', _upperBound, (value) => setState(() => _upperBound = value)),
              _buildNumberInput('Lower Bound', _lowerBound, (value) => setState(() => _lowerBound = value)),
              _buildNumberInput('Normal Level', _normalLevel, (value) => setState(() => _normalLevel = value)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: widget.onCancel,
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: _submitForm,
                    child: const Text('Add Machine'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(duration: 200.ms);
  }

  Widget _buildNumberInput(String label, int value, Function(int) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => onChanged(value - 1),
                ),
                Expanded(
                  child: TextFormField(
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    ),
                    controller: TextEditingController(text: value.toString()),
                    onChanged: (newValue) => onChanged(int.tryParse(newValue) ?? value),
                    validator: (value) => int.tryParse(value!) == null ? 'Please enter a valid number' : null,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => onChanged(value + 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newMachine = Machine(
        id: 0, // This will be set by the server
        name: _nameController.text,
        upperBound: _upperBound,
        lowerBound: _lowerBound,
        normalLevel: _normalLevel,
        metric: _selectedMetric!,
      );
      widget.onAdd(newMachine);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}

