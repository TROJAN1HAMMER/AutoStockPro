part of 'inventory.dart';

class AddScanButton extends ConsumerWidget {
  const AddScanButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    TextStyle buttonSize = const TextStyle(fontSize: 16);
    final permissionsAsyncProvider = ref.watch(permissionsProvider);
    return Consumer(
      builder: (context, ref, _) {
        return permissionsAsyncProvider.when(
          data: (data) => Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  icon: Icon((data['raw_material']['can_read'] == true)
                      ? Icons.qr_code_scanner_rounded
                      : Icons.lock_outlined),
                  onPressed: (data['raw_material']['can_read'] == true)
                      ? () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (ctx) => const QRCodeScanner()));
                        }
                      : null,
                  label: Text('Scan', style: buttonSize),
                ).animate().fadeIn(duration: 300.ms),
                TextButton.icon(
                  icon: Icon((data['raw_material']['can_create'] == true)
                      ? Icons.add_box_outlined
                      : Icons.lock_outlined),
                  onPressed: (data['raw_material']['can_create'] == true)
                      ? () {
                          ref.watch(addButtonPressedProvider.notifier).state =
                              true;
                        }
                      : null,
                  label: Text('Add', style: buttonSize),
                ).animate().fadeIn(duration: 300.ms),
              ],
            ).animate().slideY(begin: -0.2, end: 0, duration: 300.ms),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text("Failed to fetch permissions")),
        );
      },
    );
  }
}
