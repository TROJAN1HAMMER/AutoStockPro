part of 'pay_page.dart';

class EmployeePayCard extends StatefulWidget {
  final EmployeePay employee;
  final bool isEditing;
  final VoidCallback onEditPressed;
  final VoidCallback onCancelPressed;
  final Function(int pay, int overtime) onSavePressed;

  const EmployeePayCard({
    super.key,
    required this.employee,
    required this.isEditing,
    required this.onEditPressed,
    required this.onCancelPressed,
    required this.onSavePressed,
  });

  @override
  EmployeePayCardState createState() => EmployeePayCardState();
}

class EmployeePayCardState extends State<EmployeePayCard> {
  late TextEditingController payController;
  late TextEditingController overtimeController;
  int? previousPay;
  int? previousOvertime;

  @override
  void initState() {
    super.initState();
    payController =
        TextEditingController(text: widget.employee.payPerHour.toString());
    overtimeController = TextEditingController(
        text: widget.employee.overtimeExtraPayPercent.toString());
  }

  @override
  void dispose() {
    payController.dispose();
    overtimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.employee.employeeType,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'edit') {
                      widget.onEditPressed();
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [Icon(Icons.edit, size: 20,), Text('Edit  ')]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: widget.isEditing
                  ? _buildEditingContent()
                  : _buildDisplayContent(),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1, end: 0, duration: 300.ms);
  }

  Widget _buildEditingContent() {
    return Column(
      children: [
        _buildEditableField('Pay per hour', payController, '\$'),
        _buildEditableField('Overtime', overtimeController, '%'),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: widget.onCancelPressed,
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final pay = int.tryParse(payController.text) ??
                    widget.employee.payPerHour;
                final overtime = int.tryParse(overtimeController.text) ??
                    widget.employee.overtimeExtraPayPercent;
                widget.onSavePressed(pay, overtime);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDisplayContent() {
    return Column(
      children: [
        _buildAnimatedInfoRow(
            'Pay per hour', '\$${widget.employee.payPerHour}', previousPay),
        _buildAnimatedInfoRow('Overtime',
            '${widget.employee.overtimeExtraPayPercent}%', previousOvertime),
      ],
    );
  }

  Widget _buildEditableField(
      String label, TextEditingController controller, String prefix) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          border: const OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
      ),
    );
  }

  Widget _buildAnimatedInfoRow(String label, String value, int? previousValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          TweenAnimationBuilder<int>(
            tween: IntTween(
                begin: previousValue ??
                    int.parse(value.replaceAll(RegExp(r'[^\d]'), '')),
                end: int.parse(value.replaceAll(RegExp(r'[^\d]'), ''))),
            duration: const Duration(milliseconds: 500),
            builder: (context, animatedValue, child) {
              return Text(
                value.replaceAll(RegExp(r'\d+'), animatedValue.toString()),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: previousValue != null &&
                              animatedValue != previousValue
                          ? (animatedValue > previousValue
                              ? Colors.green
                              : Colors.red)
                          : null,
                    ),
              );
            },
          ),
        ],
      ),
    );
  }
}
