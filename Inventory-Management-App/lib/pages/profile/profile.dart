import 'package:app_inventory/base_service.dart';
import 'package:app_inventory/pages/login/login.dart';
import 'package:app_inventory/pages/profile/availability_page.dart';
import 'package:app_inventory/models/profile_model.dart';
import 'package:app_inventory/providers/pay_provider.dart';
import 'package:app_inventory/providers/profile_provider.dart';
import 'package:app_inventory/restart.dart';
import 'package:app_inventory/widgets/provider_error.dart';
import 'package:app_inventory/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

part 'profile_comp.dart';
part 'logout.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsyncValue = ref.watch(userProfileProvider);

    return userProfileAsyncValue.when(
      data: (userProfile) => _buildProfile(context, ref, userProfile),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
    );
  }
}
