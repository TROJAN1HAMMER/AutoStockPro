part of 'shift_page.dart';

class AddShiftDialog extends StatefulWidget {
  final Function(Shift) onAdd;

  const AddShiftDialog({super.key, required this.onAdd});

  @override
  AddShiftDialogState createState() => AddShiftDialogState();
}

class AddShiftDialogState extends State<AddShiftDialog> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now();
  String _day = 'Monday';

  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add New Shift',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(),
                  const SizedBox(height: 26),
                  _buildTimeSelectors(),
                  const SizedBox(height: 26),
                  _buildDaySelector(),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Shift Name',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        prefixIcon: const Icon(Icons.work),
      ),
      validator: (value) => value!.isEmpty ? 'Please enter a name' : null,
      onSaved: (value) => _name = value!,
    );
  }

  Widget _buildTimeSelectors() {
    return Row(
      children: [
        Expanded(child: _buildTimeSelector('Start Time', _startTime, true)),
        const SizedBox(width: 16),
        Expanded(child: _buildTimeSelector('End Time', _endTime, false)),
      ],
    );
  }

  Widget _buildTimeSelector(String label, TimeOfDay time, bool isStartTime) {
    return InkWell(
      onTap: () => _selectTime(context, isStartTime),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          prefixIcon: const Icon(Icons.access_time),
        ),
        child: Text(
          time.format(context),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }

  Widget _buildDaySelector() {
    return DropdownButtonFormField<String>(
      value: _day,
      items: _days.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
      onChanged: (value) => setState(() => _day = value!),
      decoration: InputDecoration(
        labelText: 'Day',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        prefixIcon: const Icon(Icons.calendar_today),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _submitForm,
          child: const Text('Add'),
        ),
      ],
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final newShift = Shift(
        id: 1,
        name: _name,
        startTime: '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}:00',
        endTime: '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}:00',
        day: _day,
      );
      widget.onAdd(newShift);
      Navigator.of(context).pop();
    }
  }
}

