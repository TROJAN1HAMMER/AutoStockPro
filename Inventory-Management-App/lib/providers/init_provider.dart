import 'package:app_inventory/pages/login/init_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final permissionsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final initService = InitService();
  final success = await initService.getPermissions();
  if (success) {
    return initService.permissions; 
  } else {
    throw Exception('Failed to fetch permissions');
  }
});


final inventoryInfoProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final initService = InitService();
  final success = await initService.fetchInventoryInfo();
  if (success) {
    return initService.inventoryInfo;
  } else {
    throw Exception('Failed to fetch inventory info');
  }
});