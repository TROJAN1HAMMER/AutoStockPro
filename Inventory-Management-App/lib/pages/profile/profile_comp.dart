part of 'profile.dart';

Widget _buildProfile(BuildContext context, WidgetRef ref, UserProfile profile) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProfileHeader(profile),
          const SizedBox(height: 24),
          const Text('  Personal Details'),
          const SizedBox(height: 12),
          _buildInfoCard(profile),
          const SizedBox(height: 12),
          _buildEarnings(context, ref),
          const SizedBox(height: 12),
          _buildAvailabilityButton(context),
          const SizedBox(height: 12),
          _buildActionButtons(context, ref),
        ],
      ),
    ),
  );
}

Widget _buildProfileHeader(UserProfile profile) {
  return Column(
    children: [
      CircleAvatar(
        radius: 50,
        backgroundImage: NetworkImage(profile.profilePhoto!),
      ).animate().fadeIn(duration: 1000.ms),
      const SizedBox(height: 16),
      Text(
        '${profile.firstName} ${profile.lastName}',
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(
        profile.employeeType!,
        style: const TextStyle(fontSize: 16, color: Colors.grey),
      ),
    ],
  );
}

Widget _buildInfoCard(UserProfile profile) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildInfoRow('Email', profile.email ?? 'N/A'),
          _buildInfoRow('Mobile', profile.mobileNumber!),
          _buildInfoRow('Employee Id', profile.employeeId!),
          // _buildInfoRow('Salary', '\$${profile.salary.toStringAsFixed(2)}'),
        ],
      ).animate().fadeIn(duration: 600.ms, delay: 300.ms),
    ),
  );
}

Widget _buildInfoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    ),
  );
}

// Widget _buildEarnings(BuildContext context, WidgetRef ref) {
//   final earningsAsyncValue = ref.watch(employeeEarningProvider);
//   return Card(
//       child: earningsAsyncValue.when(
//           data: (earning) {
//             Row(
//               children: [
//                 Column(
//                   children: [
//                     Text(earning.grandTotalPay.toString()),
//                     Image.network(
//                         "https://www.google.com/imgres?q=piggy%20bank%20animated&imgurl=https%3A%2F%2Fw7.pngwing.com%2Fpngs%2F92%2F300%2Fpng-transparent-piggy-bank-coin-desktop-piggy-bank-saving-mammal-cartoon.png&imgrefurl=https%3A%2F%2Fwww.pngwing.com%2Fen%2Ffree-png-bxdvl&docid=z51XHYaFds9pyM&tbnid=-qb8l4GMvFk65M&vet=12ahUKEwjOq-Dkr9-LAxWXTmwGHbF3JXUQM3oECDsQAA..i&w=920&h=500&hcb=2&ved=2ahUKEwjOq-Dkr9-LAxWXTmwGHbF3JXUQM3oECDsQAA"),
//                   ],
//                 ),
//                 Column(
//                   children: [
//                     Text("Total Hours: ${earning.totalHours}"),
//                     Text("Total Hours: ${earning.totalPay}"),
//                     Text("Total Hours: ${earning.overtimePay}"),
//                     Text("Total Hours: ${earning.overtimeHours}"),
//                   ],
//                 ),
//               ],
//             );
//           },
//           error: (error, stackTrace) => ProviderParams(error: error.toString()),
//           loading: () => const ProviderParams()));
// }

Widget _buildEarnings(BuildContext context, WidgetRef ref) {
  const TextStyle textStyle = TextStyle(fontSize: 12);
  final earningsAsyncValue = ref.watch(employeeEarningProvider);
  return Card(
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: earningsAsyncValue.when(
        data: (earning) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '\$${earning.grandTotalPay.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Icon(Icons.monetization_on_outlined,
                      color: Theme.of(context).colorScheme.primary, size: 80),
                  // Image.network(
                  //   "https://unsplash.com/photos/pink-pig-coin-bank-on-brown-wooden-table-5OUMf1Mr5pU",
                  //   height: 100,
                  //   width: 100,
                  //   fit: BoxFit.cover,
                  //   errorBuilder: (context, error, stackTrace) {
                  //     return const Icon(
                  //       Icons.image_not_supported,
                  //       size: 50,
                  //     );
                  //   },
                  // ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Hours:", style: textStyle),
                      const SizedBox(width: 40),
                      Text("${earning.totalHours}", style: textStyle),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Pay:", style: textStyle),
                      const SizedBox(width: 50),
                      Text("${earning.totalPay}", style: textStyle),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Overtime Hours:", style: textStyle),
                      const SizedBox(width: 10),
                      Text("${earning.overtimeHours}", style: textStyle),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Overtime Pay:", style: textStyle),
                      const SizedBox(width: 25),
                      Text("${earning.overtimePay}", style: textStyle),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ],
          );
        },
        error: (error, stackTrace) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Error: ${error.toString()}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
        loading: () => const Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    ),
  );
}

Widget _buildAvailabilityButton(BuildContext context) {
  return TextButton.icon(
    icon: const Icon(Icons.event_available),
    onPressed: () {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (ctx) => AvailabilityPage()),
      );
    },
    label: const Text('Availability'),
  )
      .animate()
      .fadeIn(duration: 600.ms, delay: 400.ms)
      .slideX(begin: 0.2, end: 0, duration: 600.ms, delay: 400.ms);
}

Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
  bool showPasswordFields = false;
  bool isLoading = false;
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  return StatefulBuilder(
    builder: (context, setState) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            child: showPasswordFields
                ? Column(
                    children: [
                      buildTextField(
                        context: context,
                        controller: currentPasswordController,
                        hintText: 'Current Password',
                        prefixIcon: Icons.lock,
                        obscureText: true,
                      ).animate().fadeIn().slideY(begin: -0.2, end: 0),
                      const SizedBox(height: 16),
                      buildTextField(
                        context: context,
                        controller: newPasswordController,
                        hintText: 'New Password',
                        prefixIcon: Icons.lock,
                        obscureText: true,
                      ).animate().fadeIn().slideY(begin: -0.2, end: 0),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    setState(() {
                                      currentPasswordController.clear();
                                      newPasswordController.clear();
                                      showPasswordFields = false;
                                    });
                                  },
                            child: const Text('Back'),
                          ),
                          FilledButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    setState(() {
                                      isLoading = true;
                                    });
                                    await _handleChangePassword(
                                      context,
                                      currentPasswordController.text,
                                      newPasswordController.text,
                                    );
                                    setState(() {
                                      currentPasswordController.clear();
                                      newPasswordController.clear();
                                      showPasswordFields = false;
                                      isLoading = false;
                                    });
                                  },
                            child: isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Submit'),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms),
                    ],
                  )
                : TextButton.icon(
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Change Password'),
                    onPressed: () {
                      setState(() {
                        showPasswordFields = true;
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 400.ms).slideX(
                    begin: -0.2, end: 0, duration: 600.ms, delay: 400.ms),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            onPressed: () async {
              logout(context, ref);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms, delay: 500.ms)
              .slideX(begin: 0.2, end: 0, duration: 600.ms, delay: 500.ms),
        ],
      );
    },
  );
}

Future<void> _handleChangePassword(
    BuildContext context, String currentPassword, String newPassword) async {
  final baseService = BaseService();
  final body = {
    'current_password': currentPassword,
    'new_password': newPassword,
  };

  final response =
      await baseService.call(body, 'PATCH', '/auth/change-password/');

  if (response.containsKey('error')) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${response['error']}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
