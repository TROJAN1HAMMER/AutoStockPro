// import 'dart:io';

// import 'package:app_inventory/constants/const.dart';
// import 'package:app_inventory/models/menu_model.dart';
// import 'package:app_inventory/pages/special_powers/menu/add_menu.dart';
// import 'package:app_inventory/providers/menu_provider.dart';
// import 'package:app_inventory/widgets/custom_appbar.dart';
// import 'package:app_inventory/widgets/custom_snackbar.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_animate/flutter_animate.dart';

// import 'package:http/http.dart' as http;

// part 'menu_card.dart';

// class MenuPage extends ConsumerStatefulWidget {
//   const MenuPage({super.key});

//   @override
//   ConsumerState<MenuPage> createState() => _MenuPageState();
// }

// class _MenuPageState extends ConsumerState<MenuPage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   @override
//   Widget build(BuildContext context) {
//     final menuItems = ref.watch(menuItemsProvider);

//     // Future<void> _uploadExcelFile(File file) async {
//     //   try {
//     //     var request = http.MultipartRequest(
//     //       'POST',
//     //       Uri.parse('$baseUrl/order/menu-item-excel/'),
//     //     );
//     //     request.headers['Authorization'] = 'Bearer $bearerToken';
//     //     request.files.add(await http.MultipartFile.fromPath('file', file.path));

//     //     final response = await request.send();

//     //     if (response.statusCode == 200) {
//     //       if (context.mounted) {
//     //         ScaffoldMessenger.of(context).showSnackBar(
//     //           const SnackBar(content: Text('File uploaded successfully!')),
//     //         );
//     //       }
//     //     } else {
//     //       if (context.mounted) {
//     //         ScaffoldMessenger.of(context).showSnackBar(
//     //           const SnackBar(content: Text('Failed to upload file')),
//     //         );
//     //       }
//     //     }
//     //   } catch (e) {
//     //     setState(() {
//     //       isUploading = false;
//     //     });
//     //     if (mounted) {
//     //       ScaffoldMessenger.of(context).showSnackBar(
//     //         SnackBar(content: Text('Error: $e')),
//     //       );
//     //     }
//     //   }
//     // }

//     return Scaffold(
//       appBar: const CustomAppBar(title: "Menu"),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: TextField(
//               controller: _searchController,
//               decoration: InputDecoration(
//                 hintText: 'Search menu items...',
//                 prefixIcon: const Icon(Icons.search),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   _searchQuery = value.toLowerCase();
//                 });
//               },
//             ),
//           ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0),
//           Expanded(
//             child: menuItems.when(
//               data: (items) {
//                 final filteredItems = items
//                     .where((item) =>
//                         item.name.toLowerCase().contains(_searchQuery))
//                     .toList();
//                 return ListView.builder(
//                   itemCount: filteredItems.length,
//                   itemBuilder: (context, index) {
//                     final item = filteredItems[index];
//                     return _buildMenuItem(item, index, context, ref);
//                   },
//                 );
//               },
//               loading: () => const Center(child: CircularProgressIndicator()),
//               error: (error, stack) => Center(child: Text('Error: $error')),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.of(context)
//               .push(MaterialPageRoute(builder: (ctx) => const AddMenuItem()));
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
// }



import 'dart:io';

import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/menu_model.dart';
import 'package:app_inventory/pages/special_powers/menu/add_menu.dart';
import 'package:app_inventory/providers/menu_provider.dart';
import 'package:app_inventory/widgets/custom_appbar.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

part 'menu_card.dart';

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool isUploading = false;

  @override
  Widget build(BuildContext context) {
    final menuItems = ref.watch(menuItemsProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: "Menu",
        // actions: [
        //   // IconButton to trigger file upload.
        //   IconButton(
        //     icon: const Icon(Icons.file_upload),
        //     onPressed: _showUploadDialog,
        //   ),
        // ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search menu items...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0),
          Expanded(
            child: menuItems.when(
              data: (items) {
                final filteredItems = items
                    .where((item) =>
                        item.name.toLowerCase().contains(_searchQuery))
                    .toList();
                return ListView.builder(
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return _buildMenuItem(item, index, context, ref);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (ctx) => const AddMenuItem()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
