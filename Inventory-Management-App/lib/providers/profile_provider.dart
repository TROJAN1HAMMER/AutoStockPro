import 'package:app_inventory/models/profile_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_inventory/base_service.dart';

final userProfileProvider = FutureProvider<UserProfile>((ref) async {
  final baseService = BaseService();
  
  final response = await baseService.call({}, 'GET', '/user/profile/');
  
  if (!response.containsKey('error')) {
    return UserProfile.fromJson(response);
  } else {
    throw Exception('Failed to load user profile');
  }
});
