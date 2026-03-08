import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RestartWidget extends StatefulWidget {
  final Widget child;
  const RestartWidget({super.key, required this.child});

  // Call this to rebuild the entire subtree.
  static void restartApp(BuildContext context) {
    final RestartWidgetState? state =
        context.findAncestorStateOfType<RestartWidgetState>();
    state?.restartApp();
  }

  @override
  RestartWidgetState createState() => RestartWidgetState();
}

class RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  void restartApp() {
    setState(() {
      // Generate a new UniqueKey to rebuild the ProviderScope.
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: _key,
      child: widget.child,
    );
  }
}
