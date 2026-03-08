import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/additional_info_models.dart';
import 'package:app_inventory/providers/init_provider.dart';
import 'package:app_inventory/providers/product_provider.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditQRForm extends ConsumerStatefulWidget {
  const EditQRForm({required this.qrCode, required this.context, super.key});

  final String qrCode;
  final BuildContext context;

  @override
  EditQRFormState createState() => EditQRFormState();
}

class EditQRFormState extends ConsumerState<EditQRForm>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late TextEditingController searchController;
  late TextEditingController costController;
  late TextEditingController availablePercentageController;
  late TextEditingController locationController;
  DateTime selectedDate = DateTime.now();
  String? selectedCondition;
  int? selectedStageId;
  int? selectedProductId;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    searchController = TextEditingController();
    costController = TextEditingController();
    availablePercentageController = TextEditingController();
    locationController = TextEditingController();
  }

  @override
  void dispose() {
    _animationController.dispose();
    searchController.dispose();
    costController.dispose();
    availablePercentageController.dispose();
    super.dispose();
  }

  Future<void> _sendPatchRequest() async {
    if (!_formKey.currentState!.validate()) return;

    print("inside the function");

    final Uri url = Uri.parse('$baseUrl/inventory/qrcode/${widget.qrCode}/');

    final Map<String, dynamic> body = {
      'stage': selectedStageId,
      'raw_material': selectedProductId,
      'expiry_at': '${DateFormat('yyyy-MM-dd').format(selectedDate)} 23:00:00',
      'condition': selectedCondition,
      'cost': int.tryParse(costController.text) ?? 0,
      'available_percent':
          int.tryParse(availablePercentageController.text) ?? 0,
      'location': locationController.text,
    };

    try {
      final response = await http.patch(
        url,
        headers: headersForAuth,
        body: jsonEncode(body),
      );

      final decodedResponse = jsonDecode(response.body);
      print("Response: $decodedResponse");

      String snackBarMessage = "Updated Successfully";
      bool isSuccess = true;

      if (response.statusCode < 200 || response.statusCode >= 250) {
        isSuccess = false;
        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse.containsKey('detail')) {
          snackBarMessage = decodedResponse['detail'];
        } else {
          snackBarMessage = "Failed to update";
        }
      } else {
        print("Update successful: ${response.body}");
      }
      if (mounted) {
        Navigator.of(context).pop();
        if (widget.context.mounted) {
          ScaffoldMessenger.of(widget.context).showSnackBar(SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.transparent,
              content: AnimatedSnackBarContent(
                isSuccess: isSuccess,
                message: snackBarMessage,
              )));
        }
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsyncValue = ref.watch(productProvider);
    final infoAsyncValue = ref.watch(inventoryInfoProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              TextField(
                controller: searchController,
                decoration: InputDecoration(
                  labelText: 'Search Products',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
              const SizedBox(height: 16),
              productsAsyncValue.when(
                data: (products) {
                  final filteredProducts = products
                      .where((product) => product.name
                          .toLowerCase()
                          .contains(searchController.text.toLowerCase()))
                      .toList();
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: SizedBox(
                      height: 200,
                      child: ListView.builder(
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: selectedProductId == product.id
                                  ? Theme.of(context)
                                      .primaryColor
                                      .withOpacity(0.1)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: ListTile(
                              title: Text(product.name),
                              subtitle: Text(
                                  "${product.id.toString()} ${product.metric}"),
                              onTap: () {
                                setState(() {
                                  selectedProductId = product.id;
                                });
                              },
                              trailing: selectedProductId == product.id
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : null,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                  color: selectedProductId == product.id
                                      ? Colors.green
                                      : Colors.transparent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                error: (error, stackTrace) => const Center(
                  child: Text('Failed to fetch products'),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: locationController,
                decoration: InputDecoration(
                  labelText: 'Location',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              infoAsyncValue.when(
                data: (info) {
                  final List<Stage> stages = (info['stages'] as List<dynamic>)
                      .map((e) => Stage.fromJson(e as Map<String, dynamic>))
                      .toList();
                  final conditions =
                      (info['conditions'] as List<dynamic>).cast<String>();
                  return Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: selectedStageId,
                          items: stages.map((Stage s) {
                            return DropdownMenuItem<int>(
                              value: s.id,
                              child: Text(s.stage),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedStageId = value;
                            });
                          },
                          decoration: InputDecoration(
                            labelText: 'Stage',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedCondition,
                          items: conditions.map((String condition) {
                            return DropdownMenuItem<String>(
                              value: condition,
                              child: Text(condition),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedCondition = value;
                            });
                          },
                          decoration: InputDecoration(
                            labelText: 'Condition',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                error: (error, stackTrace) => const Center(
                  child: Text("Failed to fetch info"),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Expiry Date',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('yyyy-MM-dd').format(selectedDate)),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: costController,
                      decoration: InputDecoration(
                        labelText: 'Cost',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: availablePercentageController,
                      decoration: InputDecoration(
                        labelText: 'Available %',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter available percentage';
                        }
                        final percentage = double.tryParse(value);
                        if (percentage == null || percentage == 0) {
                          return 'Available percentage must not be 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _sendPatchRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Update Inventory Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
