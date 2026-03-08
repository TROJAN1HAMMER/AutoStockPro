part of 'inventory.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final int index;
  final WidgetRef ref;

  const ProductCard({
    super.key,
    required this.product,
    required this.index,
    required this.ref,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> with TickerProviderStateMixin {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Toggle the expanded state on tap.
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic product information.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${product.quantity} ${product.metric}',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.7),
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'ID: ${product.id}',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  CustomPopUpMenu(
                    value: 'delete',
                    child: 'Delete',
                    childIcon: Icons.delete,
                    alertDialogTitle: 'Delete Raw Material',
                    alertDialogContent:
                        'All data associated with this will be deleted. It cannot be undone',
                    function: () {
                      deleteRawMaterials(product.id, context, widget.ref);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Row of product information.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoItem(
                      context, Icons.inventory, 'Stock', '${product.quantity}'),
                  _buildInfoItem(
                      context, Icons.data_usage, 'Usage', product.usage?.toString() ?? 'N/A'),
                  _buildInfoItem(context, Icons.scale, 'Unit', product.metric),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _isExpanded
                    ? Column(
                        children: [
                          const SizedBox(height: 16),
                          _buildExpandedDetails(context),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms, delay: 50.ms * widget.index)
        .slideX(begin: 0.2, end: 0, duration: 300.ms, delay: 50.ms * widget.index);
  }

  Widget _buildExpandedDetails(BuildContext context) {
    final product = widget.product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.stockDetails != null && product.stockDetails!.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stock Details:',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: 4),
              ...product.stockDetails!.map((stockDetail) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(stockDetail.stage,
                          style: Theme.of(context).textTheme.bodyMedium),
                      Text(
                        '${stockDetail.count} ${product.metric}',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
      ],
    );
  }

  Future<void> deleteRawMaterials(
      int id, BuildContext context, WidgetRef ref) async {
    String message;
    bool success;
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/inventory/raw-material/$id/'),
        headers: headersForAuth,
      );
      ref.refresh(productProvider.future);
      if (response.statusCode >= 200 && response.statusCode < 250) {
        message = "Delete item successful";
        success = true;
      } else {
        message = "Failed to delete item";
        success = false;
      }
    } catch (e) {
      message = 'Error: $e';
      success = false;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          content: AnimatedSnackBarContent(message: message, isSuccess: success),
        ),
      );
    }
  }

  Widget _buildInfoItem(
      BuildContext context, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
