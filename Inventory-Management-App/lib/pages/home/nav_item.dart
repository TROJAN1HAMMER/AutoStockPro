part of 'main_scaffold.dart';

BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index, BuildContext context, int ind) {
    return BottomNavigationBarItem(
      icon: Icon(icon).animate(target: ind == index ? 1 : 0)
        .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: 300.ms)
        .tint(color: Theme.of(context).colorScheme.primary, duration: 300.ms),
      label: label,
    );
  }