import 'dart:convert';

import 'package:app_inventory/pages/home/main_scaffold.dart';
import 'package:app_inventory/pages/login/init_calls.dart';
import 'package:app_inventory/widgets/custom_snackbar.dart';
import 'package:app_inventory/widgets/text_field.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:app_inventory/constants/const.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.inventory,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ).animate().fade(duration: 600.ms).scale(delay: 300.ms),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome Back',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fade(duration: 600.ms)
                        .slideY(begin: 0.2, duration: 600.ms),
                    const SizedBox(height: 48),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          buildTextField(
                                  controller: _phoneController,
                                  hintText: 'Phone Number',
                                  prefixIcon: Icons.phone,
                                  keyboardType: TextInputType.phone,
                                  context: context)
                              .animate()
                              .fade(delay: 300.ms, duration: 600.ms)
                              .slideY(begin: 0.2, duration: 600.ms),
                          const SizedBox(height: 16),
                          buildTextField(
                            context: context,
                            controller: _passwordController,
                            hintText: 'Password',
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                          )
                              .animate()
                              .fade(delay: 450.ms, duration: 600.ms)
                              .slideY(begin: 0.2, duration: 600.ms),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Text('Login',
                                    style: TextStyle(fontSize: 16)),
                          )
                              .animate()
                              .fade(delay: 600.ms, duration: 600.ms)
                              .scale(delay: 600.ms),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    final url = Uri.parse('$baseUrl/auth/login/');

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'mobile_no': _phoneController.text,
            'password': _passwordController.text,
          }),
        );

        setState(() => _isLoading = false);

        if (response.statusCode >= 200 && response.statusCode <= 250) {
          final data = jsonDecode(response.body);
          const storage = FlutterSecureStorage();
          bearerToken = data['token'];
          await storage.write(
              key: 'bearerTokenForInventoryApp', value: bearerToken);
          // invalidateProviders(ref);
          _notifcationSetup();
          bool p = await InitService().getPermissions();
          bool d = await InitService().fetchInventoryInfo();

          if (!p || !d) {
            throw Exception();
          }

          if (mounted) {
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (ctx) => const MainScaffold()));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Login successful!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Invalid credentials. Please try again.'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          setState(() => _isLoading = false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('An error has occurred'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        setState(() => _isLoading = false);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Login failed. Please try again.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  _notifcationSetup() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    String? token = await messaging.getToken();
    if (token != null) {
      final response = await http.patch(Uri.parse('$baseUrl/user/profile/'),
          body: jsonEncode({"fcm_token": token}), headers: headersForAuth);

      if (response.statusCode < 200 || response.statusCode > 250) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.transparent,
              content: AnimatedSnackBarContent(
                isSuccess: false,
                message: "Nofication set up failed",
              ),
            ),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.transparent,
            content: AnimatedSnackBarContent(
              isSuccess: false,
              message: "Failed to get token, Restart app",
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
