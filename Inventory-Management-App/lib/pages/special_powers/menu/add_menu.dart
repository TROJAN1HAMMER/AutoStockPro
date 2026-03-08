import 'dart:io';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/product_models.dart';
import 'package:app_inventory/providers/menu_provider.dart';
import 'package:app_inventory/providers/product_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddMenuItem extends ConsumerStatefulWidget {
  const AddMenuItem({super.key});

  @override
  ConsumerState<AddMenuItem> createState() => _AddMenuItemState();
}

class _AddMenuItemState extends ConsumerState<AddMenuItem> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _searchController = TextEditingController();
  final _usageController = TextEditingController();
  final List<Product> _selectedProducts = [];
  String _searchQuery = '';

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _searchController.dispose();
    _usageController.dispose();
    super.dispose();
  }

  void _addProduct(Product product) {
    if (_usageController.text.isNotEmpty) {
      setState(() {
        _selectedProducts.add(product);
        _searchController.clear();
        _usageController.clear();
      });
    }
  }

  void _removeProduct(Product product) {
    setState(() {
      _selectedProducts.removeWhere((p) => p.id == product.id);
    });
  }

  Future<void> _saveMenuItem() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          content: AnimatedSnackBarContent(
              message: 'Please fill all fields and add at least one product',
              isSuccess: false),
        ),
      );
      return;
    }

    final body = {
      "name": _nameController.text,
      "price": double.parse(_priceController.text),
      "ingredients": _selectedProducts
          .map((p) => {
                "raw_material": p.id,
                "usage": int.parse(p.usage.toString()),
              })
          .toList(),
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/order/menu-item/'),
        headers: {...headersForAuth, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode >= 201 && response.statusCode <= 250) {
        if (mounted) {
          Navigator.pop(context, true);
          ref.refresh(menuItemsProvider);
        }
      } else {
        throw Exception('Failed to add menu item');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productProvider);
    bool isUploading = false;

    Future<void> uploadExcelFile(File file) async {
      try {
        setState(() {
          isUploading = true;
        });
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('$baseUrl/order/menu-item-excel/'),
        );
        request.headers['Authorization'] = 'Bearer $bearerToken';
        request.files.add(await http.MultipartFile.fromPath('file', file.path));

        final response = await request.send();

        if (response.statusCode == 200) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                content: AnimatedSnackBarContent(
                    message: "File uploaded successfully", isSuccess: true),
              ),
            );
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                content: AnimatedSnackBarContent(
                    message: "File upload failed", isSuccess: false),
              ),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        setState(() {
          isUploading = false;
        });
      }
    }

    void showUploadDialog() {
      showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          File? selectedFile;
          bool isValid = false;
          String? errorText;

          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text("Upload Excel File"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.file_present_sharp),
                      onPressed: () async {
                        FilePickerResult? result =
                            await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['xls', 'xlsx'],
                        );
                        if (result != null &&
                            result.files.single.path != null) {
                          File file = File(result.files.single.path!);
                          String fileName =
                              file.path.split(Platform.pathSeparator).last;
                          setState(() {
                            selectedFile = file;
                            if (fileName.toLowerCase().endsWith('.xls') ||
                                fileName.toLowerCase().endsWith('.xlsx')) {
                              isValid = true;
                              errorText = null;
                            } else {
                              isValid = false;
                              errorText =
                                  "Invalid file format. Please select an Excel file.";
                            }
                          });
                        }
                      },
                      label: const Text("Choose File"),
                    ),
                    const SizedBox(height: 8),
                    if (selectedFile != null)
                      Text(
                        "Selected file: ${selectedFile!.path.split(Platform.pathSeparator).last}",
                        style: const TextStyle(color: Colors.green),
                      ),
                    if (selectedFile != null && !isValid)
                      Text(errorText ?? '',
                          style:
                              const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text("Cancel"),
                  ),
                  FilledButton(
                    onPressed: (selectedFile != null && isValid && !isUploading)
                        ? () async {
                            await uploadExcelFile(selectedFile!);
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          }
                        : null,
                    child: const Text("Save"),
                  ),
                ],
              );
            },
          );
        },
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Add Menu Item',
        actions: [
          IconButton(
            onPressed: () {
              showUploadDialog();
            },
            icon: const FaIcon(FontAwesomeIcons.fileExcel),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Menu Item Name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2, end: 0),
              const SizedBox(height: 16),
              TextField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
              ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.2, end: 0),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedProducts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final product = entry.value;
                  final availableColors = Colors.primaries
                      .where((color) => color != Colors.red)
                      .toList();
                  final baseColor =
                      availableColors[index % availableColors.length];
                  return Chip(
                    elevation: 0,
                    shape: LinearBorder.none,
                    backgroundColor: baseColor.withOpacity(0.2),
                    label: Text(
                      '${product.name} (${product.usage} ${product.usageMetric})',
                      style: TextStyle(color: baseColor),
                    ),
                    deleteIcon: Icon(Icons.close, color: baseColor),
                    onDeleted: () => _removeProduct(product),
                  ).animate().fadeIn(duration: 300.ms).scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1, 1),
                      );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search Products',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 16),
              products.when(
                data: (productList) {
                  final filteredProducts = productList
                      .where((product) =>
                          product.name.toLowerCase().contains(_searchQuery))
                      .toList();
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      Product product = filteredProducts[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          padding: const EdgeInsets.only(
                              top: 8, bottom: 8, left: 12),
                          width: double.infinity,
                          height: double.infinity,
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      product.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(product.usageMetric),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.add_circle_outline,
                                    color:
                                        Theme.of(context).colorScheme.primary),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text('Add ${product.name}'),
                                      content: TextField(
                                        controller: _usageController,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Usage (${product.usageMetric})',
                                          border: const OutlineInputBorder(),
                                        ),
                                        keyboardType: TextInputType.number,
                                      ),
                                      actions: [
                                        TextButton(
                                          child: const Text('Cancel'),
                                          onPressed: () =>
                                              Navigator.pop(context),
                                        ),
                                        FilledButton(
                                          child: const Text('Add'),
                                          onPressed: () {
                                            product.usage = int.tryParse(
                                                _usageController.text);
                                            _addProduct(product);
                                            Navigator.pop(context);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 300.ms, delay: (50 * index).ms)
                          .scale(
                              begin: const Offset(0.8, 0.8),
                              end: const Offset(1, 1));
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Error: $error')),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveMenuItem,
        label: const Text('Save Item'),
        icon: const Icon(Icons.save),
      ),
    );
  }
}
