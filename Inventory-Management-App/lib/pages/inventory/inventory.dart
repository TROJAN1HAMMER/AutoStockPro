import 'dart:convert';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/pages/inventory/qr_code/qr_code_scan.dart';
import 'package:app_inventory/providers/init_provider.dart';
import 'package:app_inventory/providers/stock_provider.dart';
import 'package:app_inventory/providers/product_provider.dart';
import 'package:app_inventory/widgets/custom_popup_menu.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '../../../models/stock_item_model.dart';
import '../../../models/product_models.dart';

part 'inventory_item.dart';
part 'product_item.dart';
part 'add_scan_button.dart';
part 'add_prod_card.dart';

class InventoryListPage extends ConsumerStatefulWidget {
  const InventoryListPage({super.key});

  @override
  ConsumerState<InventoryListPage> createState() => _InventoryListPageState();
}

class _InventoryListPageState extends ConsumerState<InventoryListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(
        () => ref.read(stockInventoryProvider.notifier).fetchInventory());
    Future.microtask(() => ref.read(permissionsProvider));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = ref.watch(permissionsProvider);

    return Consumer(
      builder: (context, ref, child) {
        return permissions.when(
          data: (data) {
            final canAddOrScan = (data['raw_material']['can_create'] ||
                data['qr_code']['can_read']);

            return Scaffold(
              backgroundColor: Theme.of(context).colorScheme.surface,
              appBar: (data['stock']['can_read'] == true &&
                      data['raw_material']['can_read'] == true)
                  ? AppBar(
                      title: TabBar(
                        onTap: (value) {
                          setState(() {
                            _tabController.index = value;
                          });
                        },
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'Stock'),
                          Tab(text: 'Raw Materials'),
                        ],
                      ),
                    )
                  : null,
              body: Column(
                children: [
                  (!data['stock']['can_read'] &&
                          data['raw_material']['can_read'])
                      // ? _buildSearchBar(context, true)
                      // : _buildSearchBar(context, false),
                      ? _buildSearchBar(context)
                      : _buildSearchBar(context),
                  (data['stock']['can_read'] == true &&
                          data['raw_material']['can_read'] == true)
                      ? Expanded(
                          child: TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: _tabController,
                            children: [
                              _buildStockList(),
                              _buildProductList(),
                            ],
                          ),
                        )
                      : (data['stock']['can_read'] == true)
                          ? Expanded(child: _buildStockList())
                          : (data['stock']['can_read'] == true)
                              ? Expanded(child: _buildProductList())
                              : const Center(
                                  child: Text(
                                      'You dont have permission to view stock or inventory')),
                ],
              ),
              floatingActionButton: (canAddOrScan && _tabController.index == 1)
                  ? Consumer(
                      builder: (context, ref, _) {
                        final addProductMode =
                            ref.watch(addButtonPressedProvider);
                        return GestureDetector(
                          onLongPress: () {
                            print(
                                '<><><><<><<><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>');
                            print(data['raw_material']['can_create']);
                            if (!addProductMode &&
                                data['raw_material']['can_create']) {
                              ref
                                  .read(addButtonPressedProvider.notifier)
                                  .state = true;
                            } else {
                              if (!addProductMode) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (ctx) => const QRCodeScanner()),
                                );
                              } else {
                                ref
                                    .read(addButtonPressedProvider.notifier)
                                    .state = false;
                              }
                            }
                          },
                          child: FloatingActionButton(
                            onPressed: () {
                              if (!addProductMode) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (ctx) => const QRCodeScanner()),
                                );
                              } else {
                                ref
                                    .read(addButtonPressedProvider.notifier)
                                    .state = false;
                              }
                            },
                            child: Icon(addProductMode
                                ? Icons.cancel
                                : Icons.qr_code_scanner),
                          ),
                        );
                      },
                    )
                  : null,
            );
          },
          error: (error, stackTrace) =>
              const Center(child: Text('Failed to load permissions')),
          loading: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    // bool noTab,
  ) {
    final permissions = ref.watch(permissionsProvider);
    return permissions.when(
      data: (data) {
        // final canAddOrScan =
        //     (data['raw_material']['can_create'] || data['qr_code']['can_read']);
        return Container(
          padding:
              const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 10),
          child: Column(
            children: [
              TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: Icon(Icons.search,
                      color: Theme.of(context).colorScheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                style:
                    TextStyle(color: Theme.of(context).colorScheme.onSurface),
              ),
              // if (canAddOrScan && noTab)
              //   const AddScanButton()
              // else if (canAddOrScan && !noTab && _tabController.index == 1)
              //   const AddScanButton()
            ],
          ),
        );
      },
      error: (error, stackTrace) =>
          const Center(child: Text('Failed to get permission')),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildStockList() {
    final filteredInventory = ref.watch(filteredStockInventoryProvider);
    final filteredItems = filteredInventory
        .where((item) => item.product!.name
            .toLowerCase()
            .contains(searchQuery.toLowerCase()))
        .toList();

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(stockInventoryProvider.notifier).fetchInventory(),
      child: ListView.builder(
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          return InventoryItemCard(item: filteredItems[index], index: index)
              .animate()
              .fadeIn(duration: 600.ms, delay: 50.ms * index)
              .slideY(
                  begin: 0.2,
                  end: 0,
                  curve: Curves.easeOutQuad,
                  duration: 600.ms,
                  delay: 50.ms * index);
        },
      ),
    );
  }

  Widget _buildProductList() {
    final productsAsyncValue = ref.watch(productProvider);
    final addButtonPressed = ref.watch(addButtonPressedProvider);

    return Column(
      children: [
        Expanded(
          child: productsAsyncValue.when(
            data: (products) {
              final filteredProducts = products
                  .where((product) => product.name
                      .toLowerCase()
                      .contains(searchQuery.toLowerCase()))
                  .toList();

              return RefreshIndicator(
                onRefresh: () => ref.refresh(productProvider.future),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      if (addButtonPressed) const AddProdCard(),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          return ProductCard(
                                  product: filteredProducts[index],
                                  index: index,
                                  ref: ref)
                              .animate()
                              .fadeIn(duration: 10.ms, delay: 5.ms * index)
                              .slideY(
                                  begin: 0.2,
                                  end: 0,
                                  curve: Curves.easeOutQuad,
                                  duration: 10.ms,
                                  delay: 5.ms * index);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ],
    );
  }
}
