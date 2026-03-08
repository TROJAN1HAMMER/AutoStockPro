import 'package:flutter/material.dart';

class ProviderParams extends StatelessWidget {
  const ProviderParams({super.key, this.error = ''});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: (error == '') ? const CircularProgressIndicator() : Text(error),
    );
  }
}
