import 'package:flutter/material.dart';

class CustomPopUpMenu extends StatelessWidget {
  const CustomPopUpMenu({
    required this.value,
    required this.child,
    this.childIcon,
    required this.alertDialogTitle,
    required this.function,
    this.alertDialogContent,
    this.color,
    super.key,
  });

  final IconData? icon = Icons.more_vert;
  final IconData? childIcon;
  final Color? color;
  final String value;
  final String child;
  final String alertDialogTitle;
  final String? alertDialogContent;
  final Function function;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        icon ?? Icons.more_vert,
        color: color ?? Theme.of(context).colorScheme.onSurface,
      ),
      onSelected: (value) async {
        if (value == value) {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(alertDialogTitle),
              content:
                  alertDialogContent != null ? Text(alertDialogContent!) : null,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Ok'),
                ),
              ],
            ),
          );
          if (confirmed == true) {
            if (context.mounted) {
              function();
            }
          }
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: value,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(child),
              Icon(childIcon)
            ],
          ),
        ),
      ],
    );
  }
}
