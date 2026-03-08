import 'package:app_inventory/base_service.dart';

class InitService {
  final BaseService _baseService = BaseService();
  Map<String, dynamic> permissions = {};
  Map<String, dynamic> inventoryInfo = {};

  Future<bool> getPermissions() async {
    const String url = '/auth/permissions/';
    final response = await _baseService.call({}, 'GET', url);

    if (response.containsKey('error')) {
      // print('Error fetching permissions: ${response['error']}');
      return false;
    } else {
      permissions = response;
      // print('Permissions fetched: ${permissions['profile']}');
      return true;
    }
  }

  Future<bool> fetchInventoryInfo() async {
    const String url = '/inventory/add-info/';
    final response = await _baseService.call({}, 'GET', url);

    if (response.containsKey('error')) {
      // print('Error fetching inventory info: ${response['error']}');
      return false;
    } else {
      inventoryInfo = response;
      // print('Inventory Info fetched: ${inventoryInfo['stages']}');
      return true;
    }
  }
}
