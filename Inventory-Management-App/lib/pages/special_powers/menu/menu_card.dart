part of 'menu.dart';

Widget _buildMenuItem(
    MenuItem item, int index, BuildContext context, WidgetRef ref) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
    child: Dismissible(
      direction: DismissDirection.endToStart,
      key: ValueKey<int>(item.id),
      confirmDismiss: (direction) async {
        final shouldDelete = await _showDeletionDialog(item, context);
        return shouldDelete ?? false;
      },
      onDismissed: (direction) {
        ref.refresh(menuItemsProvider);
      },
      background: Container(
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.red[300],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.delete_outline),
          ],
        ),
      ),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ExpansionTile(
          title: Text(
            item.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          subtitle: Text(
            '\$${item.price.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.green),
          ),
          leading: CircleAvatar(
            backgroundColor: Colors.primaries[index % Colors.primaries.length],
            child: Text(
              item.name[0],
              style: const TextStyle(color: Colors.white),
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      ...item.ingredients.map(
                        (ingredient) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Text(
                              '• ${ingredient.name}: ${ingredient.usage} ${ingredient.usageMetric}',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () async {
                      await _showDeletionDialog(item, context);
                      ref.refresh(menuItemsProvider);
                    },
                    icon: const Icon(
                      Icons.delete_outlined,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 500.ms, delay: (100 * index).ms)
          .slideX(begin: 0.2, end: 0),
    ),
  );
}

Future<bool> deleteMenuItem(int id, BuildContext context) async {
  final response = await http.delete(Uri.parse("$baseUrl/order/menu-item/$id/"),
      headers: headersForAuth);
  bool isSuccess;
  if (response.statusCode >= 200 && response.statusCode <= 250) {
    isSuccess = true;
  } else {
    isSuccess = false;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        content: AnimatedSnackBarContent(
          message: isSuccess ? "Menu item deleted!" : "Deletion failed",
          isSuccess: isSuccess,
        ),
      ),
    );
  }
  return isSuccess;
}

Future<bool?> _showDeletionDialog(MenuItem item, BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Delete Menu Item"),
        content: const Text(
            "Are you sure you want to delete the item? This action is irreversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () async {
              final isDeleted = await deleteMenuItem(item.id, context);
              if (context.mounted) {
                Navigator.of(context).pop(isDeleted);
              }
            },
            child: const Text("Delete"),
          ),
        ],
      );
    },
  );
}
