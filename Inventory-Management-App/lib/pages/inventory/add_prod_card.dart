part of 'inventory.dart';

class AddProdCard extends ConsumerStatefulWidget {
  const AddProdCard({super.key});

  @override
  AddProdCardState createState() => AddProdCardState();
}

class AddProdCardState extends ConsumerState<AddProdCard> {
  late TextEditingController productName;
  late TextEditingController productQuantity;
  late TextEditingController productUsage;

  @override
  void initState() {
    super.initState();
    productName = TextEditingController();
    productQuantity = TextEditingController();
    productUsage = TextEditingController();
  }

  @override
  void dispose() {
    productName.dispose();
    productQuantity.dispose();
    productUsage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: productName,
                      decoration: const InputDecoration(hintText: 'Raw Material Name'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'ID',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoItem(context, Icons.inventory, 'Stock', productQuantity, ref, 'quantity_metrics'),
                  _buildInfoItem(context, Icons.data_usage, 'Usage', productUsage, ref, 'usage_metrics'),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      ref.watch(addButtonPressedProvider.notifier).state = false;
                      ref.invalidate(selectedMetricProvider);
                      ref.invalidate(selectedUsageMetricProvider);
                    },
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () {
                      _saveProduct(productName.text, productQuantity.text, productUsage.text, ref);
                      ref.invalidate(selectedMetricProvider);
                      ref.invalidate(selectedUsageMetricProvider);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProduct(String name, String quantity, String usage, WidgetRef ref) async {
    final selectedQuantityMetric = ref.watch(selectedMetricProvider);
    final selectedUsageMetric = ref.watch(selectedUsageMetricProvider);

    final Map<String, dynamic> productData = {
      "name": name,
      "quantity": int.tryParse(quantity) ?? 0,
      "quantity_metric": selectedQuantityMetric.isEmpty ? "Unit" : selectedQuantityMetric,
      "usage": int.tryParse(usage) ?? 0,
      "usage_metric": selectedUsageMetric.isEmpty ? "Piece" : selectedUsageMetric,
    };

    Map<String, String> header = {
      "Content-Type": "application/json",
      "Authorization": "Bearer $bearerToken"
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inventory/raw-material/'),
        body: jsonEncode(productData),
        headers: header,
      );

      if (response.statusCode >= 201 && response.statusCode < 250) {
        ref.refresh(productProvider);
        if (ref.context.mounted) {
          ScaffoldMessenger.of(ref.context).showSnackBar(
            const SnackBar(
              content: AnimatedSnackBarContent(message: "Added Product!", isSuccess: true),
              backgroundColor: Colors.transparent,
            ),
          );
        }
        ref.watch(addButtonPressedProvider.notifier).state = false;
      } else {
        if (ref.context.mounted) {
          ScaffoldMessenger.of(ref.context).showSnackBar(
            const SnackBar(
              content: AnimatedSnackBarContent(message: "Failed to Add Product", isSuccess: false),
              backgroundColor: Colors.transparent,
            ),
          );
        }
      }
    } catch (e) {
      if (ref.context.mounted) {
        ScaffoldMessenger.of(ref.context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, TextEditingController controller, WidgetRef ref, String metricType) {
    final metricsAsyncValue = ref.watch(inventoryInfoProvider);

    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: 40,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(vertical: 5.0),
                isDense: true,
              ),
            ),
          ),
          metricsAsyncValue.when(
            data: (data) {
              final metrics = List<String>.from(data[metricType] as List<dynamic>);
              final selectedMetric = (metricType == 'quantity_metrics')
                  ? ref.watch(selectedMetricProvider)
                  : ref.watch(selectedUsageMetricProvider);
              
              return PopupMenuButton<String>(
                onSelected: (String newValue) {
                  if (metricType == 'quantity_metrics') {
                    ref.read(selectedMetricProvider.notifier).state = newValue;
                  } else {
                    ref.read(selectedUsageMetricProvider.notifier).state = newValue;
                  }
                },
                itemBuilder: (BuildContext context) => metrics.map((String metric) {
                  return PopupMenuItem<String>(
                    value: metric,
                    child: Text(metric),
                  );
                }).toList(),
                child: Text(selectedMetric.isEmpty ? 'Select Metric' : selectedMetric),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (error, stack) => Text('Error: $error'),
          )
        ],
      ),
    );
  }
}