
part of 'qr_code_scan.dart';

void showProductDetails(
    WidgetRef ref, BuildContext ctx, InventoryItem? item, String qrCode) {
  bool isEditing = false;

  showModalBottomSheet(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.2,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) {
          return StatefulBuilder(
            builder: (ctx, setState) {
              final permissions = ref.watch(permissionsProvider);

              return permissions.when(
                data: (data) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      controller: controller,
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item == null)
                              OutlinedButton(
                                  onPressed: () {}, child: const Text('Add')),
                            if (item?.product != null)
                              Center(
                                child: Container(
                                  width: 40,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(2.5),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  isEditing
                                      ? 'Map'
                                      : item?.product?.name ?? 'Unknown Product',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                if (data['qr_code']['can_update'] == true)
                                  !isEditing
                                      ? TextButton.icon(
                                          onPressed: () {
                                            setState(() {
                                              isEditing = true;
                                            });
                                          },
                                          icon: const Icon(Icons.edit),
                                          label: const Text("Edit"),
                                        )
                                      : TextButton(
                                          onPressed: () {
                                            setState(() {
                                              isEditing = false;
                                            });
                                          },
                                          child: const Text('Cancel'),
                                        ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            !isEditing
                                ? Column(
                                    children: [
                                      _buildInfoCardSheet(
                                        context,
                                        title: 'Product Details',
                                        children: [
                                          _buildInfoRowSheet(
                                              'ID',
                                              item?.product?.id.toString() ??
                                                  'N/A'),
                                          _buildInfoRowSheet(
                                              'Quantity',
                                              '${item?.product?.quantity ?? 0} ${item?.product?.metric ?? ''}'),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      _buildInfoCardSheet(
                                        context,
                                        title: 'Inventory Details',
                                        children: [
                                          _buildInfoRowSheet('Scanned By',
                                              item?.scannedBy ?? 'N/A'),
                                          _buildInfoRowSheet(
                                              'Expiry Date',
                                              item?.expiryAt != null
                                                  ? _formatDateSheet(
                                                      item!.expiryAt!)
                                                  : 'N/A'),
                                          _buildInfoRowSheet(
                                              'Condition',
                                              item?.condition ?? 'N/A',
                                              color: item?.conditionColor ??
                                                  Colors.orange),
                                          _buildInfoRowSheet(
                                              'Last Scanned',
                                              item?.lastScannedAt != null
                                                  ? _formatDateSheet(
                                                      item!.lastScannedAt!)
                                                  : 'N/A'),
                                          _buildInfoRowSheet('Cost',
                                              '\$${item?.cost?.toStringAsFixed(2) ?? '0.00'}'),
                                          _buildInfoRowSheet('Available',
                                              '${item?.availablePercent ?? 0}%'),
                                          _buildInfoRowSheet('Stage',
                                              'Stage ${item?.stage ?? 'N/A'}'),
                                        ],
                                      ),
                                      const SizedBox(height: 32),
                                    ],
                                  )
                                : EditQRForm(qrCode: qrCode, context: context),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                error: (error, stackTrace) =>
                    const Center(child: Text('Failed to load permissions')),
                loading: () => const Center(child: CircularProgressIndicator()),
              );
            },
          );
        },
      );
    },
  );
}


Widget _buildInfoCardSheet(BuildContext context,
    {required String title, required List<Widget> children}) {
  return Card(
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}

Widget _buildInfoRowSheet(String label, String value, {Color? color}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    ),
  );
}

String _formatDateSheet(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
