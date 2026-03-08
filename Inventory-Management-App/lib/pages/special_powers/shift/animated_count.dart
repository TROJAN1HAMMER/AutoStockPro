part of 'shift_page.dart';

class AnimatedCount extends StatelessWidget {
  final int count;

  const AnimatedCount({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: IntTween(begin: 0, end: count),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _getCountColor(context, count).withOpacity(0.1),
          ),
          child: Center(
            child: Text(
              '$value',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getCountColor(context, count),
                  ),
            ),
          ),
        );
      },
    );
  }

  Color _getCountColor(BuildContext context, int count) {
    if (count == 0) return Theme.of(context).colorScheme.error;
    return Theme.of(context).colorScheme.primary;
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

