import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/providers/employee_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math' show sin, pi;
import 'package:simple_animations/simple_animations.dart';

import 'package:app_inventory/providers/init_provider.dart';

class AddEmployeePage extends ConsumerStatefulWidget {
  const AddEmployeePage({super.key});
  @override
  AddEmployeePageState createState() => AddEmployeePageState();
}

class AddEmployeePageState extends ConsumerState<AddEmployeePage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedEmployeeType;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add Employee'),
      body: Stack(
        children: [
          _AnimatedBackground(),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // _buildHeader(),
                    const SizedBox(height: 32),
                    _buildForm(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    const double space = 25;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEmployeeTypeDropdown(),
          const SizedBox(height: space),
          _buildAnimatedTextField(_firstNameController, 'First Name'),
          const SizedBox(height: space),
          _buildAnimatedTextField(_lastNameController, 'Last Name'),
          const SizedBox(height: space),
          _buildAnimatedTextField(
              _mobileNumberController, 'Mobile Number', TextInputType.phone),
          const SizedBox(height: space),
          _buildAnimatedTextField(_employeeIdController, 'Employee ID'),
          const SizedBox(height: space),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildEmployeeTypeDropdown() {
    final employeeTypes = ref.watch(inventoryInfoProvider);
    return employeeTypes.when(
      data: (data) {
        final types = List<String>.from(data['employee_types'] ?? []);
        return DropdownButtonFormField<String>(
          value: _selectedEmployeeType,
          items: types.isNotEmpty
              ? types
                  .map((type) => DropdownMenuItem(
                      value: type.toLowerCase(), child: Text(type)))
                  .toList()
              : [
                  const DropdownMenuItem(
                      value: null, child: Text('No types available'))
                ],
          onChanged: (value) => setState(() => _selectedEmployeeType = value),
          dropdownColor: Theme.of(context).cardColor,
          decoration: InputDecoration(
            labelText: 'Employee Type',
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  width: 2,
                )),
            filled: true,
          ),
          validator: (value) =>
              value == null ? 'Please select an employee type' : null,
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const Text('Failed to load employee types'),
    );
  }

  Widget _buildAnimatedTextField(TextEditingController controller, String label,
      [TextInputType? keyboardType]) {
    return CustomAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutQuad,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 50 * (1 - value)),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                labelText: label,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.transparent,
              ),
              validator: (value) =>
                  value!.isEmpty ? 'This field is required' : null,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: _isLoading ? 50 : 200,
        height: 50,
        child: FilledButton(
          onPressed: _isLoading ? null : _submitForm,
          style: FilledButton.styleFrom(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          ),
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Add Employee', style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/user/employee/'),
          headers: headersForAuth,
          body: jsonEncode({
            'employee_type': _selectedEmployeeType,
            'first_name': _firstNameController.text,
            'last_name': _lastNameController.text,
            'mobile_number': int.parse(_mobileNumberController.text),
            'employee_id': _employeeIdController.text,
          }),
        );

        if (response.statusCode == 201) {
          if (mounted) {
            Navigator.of(context).pop();
          }
          _showSnackBar('Employee added successfully!', true);
          ref.refresh(employeeProvider);
          _resetForm();
        } else {
          _showSnackBar('Failed to add employee. Please try again.', false);
        }
      } catch (e) {
        _showSnackBar('An error occurred. Please try again.', false);
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _resetForm() {
    _selectedEmployeeType = null;
    _firstNameController.clear();
    _lastNameController.clear();
    _mobileNumberController.clear();
    _employeeIdController.clear();
    _formKey.currentState!.reset();
  }

  void _showSnackBar(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            AnimatedSnackBarContent(message: message, isSuccess: isSuccess),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}

class _AnimatedBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 20),
      builder: (context, value, child) {
        return Container(
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     begin: Alignment.topLeft,
          //     end: Alignment.bottomRight,
          //     colors: [
          //       Color.lerp(Colors.blue[700], Colors.purple[700], value)!,
          //       Color.lerp(Colors.blue[400], Colors.purple[400], value)!,
          //     ],
          //   ),
          // ),
          child: CustomPaint(
            painter: _BackgroundPainter(context, value),
            child: Container(),
          ),
        );
      },
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final double animationValue;
  final BuildContext context;

  _BackgroundPainter(this.context, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Theme.of(context).colorScheme.inverseSurface.withOpacity(0.1);
    final path = Path();

    for (var i = 0; i < 5; i++) {
      final x = size.width * (i / 5 + animationValue * 0.2) % size.width;
      final y = size.height *
              sin(x / size.width * 3 * pi + animationValue * pi) *
              0.2 +
          size.height * 0.5;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
