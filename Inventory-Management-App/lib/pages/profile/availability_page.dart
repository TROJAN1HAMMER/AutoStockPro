import 'package:app_inventory/providers/availability_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class AvailabilityPage extends ConsumerWidget {
  AvailabilityPage ({super.key});
  
  final List<String> days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(availabilityProvider);

    return Scaffold(
      appBar: AppBar(
                centerTitle: true,
                title: Text(
                  'Weekly Availability',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                elevation: 0,
                backgroundColor: Colors.transparent,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary.withOpacity(0.8),
                        Theme.of(context).colorScheme.primary.withOpacity(0.7),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, end: 0, duration: 500.ms),
              ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: ListView.builder(
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            final daySlots = availability.where((slot) => slot.day == day).toList();
        
            return Card(
              margin: const EdgeInsets.all(8),
              child: ExpansionTile(
                title: Text(day),
                children: [
                  ...daySlots.map((slot) => ListTile(
                        title: Text('${formatTime(slot.startTime)} - ${formatTime(slot.endTime)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => ref.read(availabilityProvider.notifier).deleteSlot(slot.id),
                        ),
                      )),
                  ListTile(
                    title: const Text('Add Slot'),
                    trailing: const Icon(Icons.add),
                    onTap: () => _showAddSlotDialog(context, ref, day),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String formatTime(String time) {
    final parsedTime = DateFormat('HH:mm:ss').parse(time);
    return DateFormat('h:mm a').format(parsedTime);
  }

  void _showAddSlotDialog(BuildContext context, WidgetRef ref, String day) {
    showDialog(
      context: context,
      builder: (context) => AddSlotDialog(day: day, onAdd: (start, end) {
        ref.read(availabilityProvider.notifier).addSlot(day, start, end);
        Navigator.of(context).pop();
      }),
    );
  }
}

class AddSlotDialog extends StatefulWidget {
  final String day;
  final Function(String, String) onAdd;

  const AddSlotDialog({super.key, required this.day, required this.onAdd});

  @override
  AddSlotDialogState createState() => AddSlotDialogState();
}

class AddSlotDialogState extends State<AddSlotDialog> {
  late TimeOfDay startTime;
  late TimeOfDay endTime;

  @override
  void initState() {
    super.initState();
    startTime = const TimeOfDay(hour: 9, minute: 0);
    endTime = const TimeOfDay(hour: 17, minute: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Availability for ${widget.day}', style: TextStyle(
        fontSize: Theme.of(context).textTheme.titleLarge!.fontSize
      ),),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Start Time'),
            trailing: Text(startTime.format(context)),
            onTap: () async {
              final picked = await showTimePicker(context: context, initialTime: startTime);
              if (picked != null) setState(() => startTime = picked);
            },
          ),
          ListTile(
            title: const Text('End Time'),
            trailing: Text(endTime.format(context)),
            onTap: () async {
              final picked = await showTimePicker(context: context, initialTime: endTime);
              if (picked != null) setState(() => endTime = picked);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FilledButton(
          child: const Text('Add'),
          onPressed: () {
            widget.onAdd(
              '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}:00',
              '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}:00',
            );
          },
        ),
      ],
    );
  }
}