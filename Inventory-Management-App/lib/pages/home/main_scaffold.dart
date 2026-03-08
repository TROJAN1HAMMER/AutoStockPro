import 'package:app_inventory/models/schedule%20model/cancellation.dart';
import 'package:app_inventory/models/schedule%20model/schedule_request_model.dart';
import 'package:app_inventory/pages/inventory/inventory.dart';
import 'package:app_inventory/pages/profile/profile.dart';
import 'package:app_inventory/pages/special_powers/machine/machine_page.dart';
import 'package:app_inventory/pages/special_powers/manage.dart';
import 'package:app_inventory/pages/test/test_page.dart';
import 'package:app_inventory/providers/init_provider.dart';
import 'package:app_inventory/providers/schedule_provider.dart';
import 'package:app_inventory/widgets/provider_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:badges/badges.dart' as badges;

part 'nav_item.dart';
part 'schedule_req_dial.dart';
part 'schedule_req_card.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _currentIndex = 0;
  int _requestCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchScheduleRequests();
  }

  Future<void> _fetchScheduleRequests() async {
    final requests =
        await ref.read(scheduleProvider.notifier).fetchScheduleRequests();
    setState(() {
      final uniqueRequests = {
        for (var request in requests)
          '${request.date}-${request.shift.id}': request
      }.values.toList();
      _requestCount =
          uniqueRequests.where((request) => request.isEligible).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final permission = ref.watch(permissionsProvider);

    return Consumer(
      builder: (context, ref, child) {
        return permission.when(
          data: (data) {
            bool fourthNavButton = data['shift']['can_read'];
            bool empfourthNavButton =
                !data['shift']['can_read'] && data['machine']['can_read'];

            List<Widget> pages = [
              const InventoryListPage(),
              const EmployeeScheduleScreen(),
              if (fourthNavButton) const Manage(),
              if (empfourthNavButton) const MachinePage(),
              const ProfilePage(),
            ];
            List<String> titles = [
              'Inventory',
              'Schedule',
              if (fourthNavButton) 'Manage',
              if (empfourthNavButton) 'Machine',
              'Profile'
            ];

            return Scaffold(
              appBar: AppBar(
                centerTitle: true,
                title: Text(
                  titles[_currentIndex],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
                    .animate(key: ValueKey(titles[_currentIndex]))
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: -0.1, end: 0, duration: 300.ms),
                elevation: 0,
                backgroundColor: Colors.transparent,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary.withOpacity(0.8),
                        Theme.of(context).colorScheme.primary.withOpacity(0.7),
                      ],
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: -0.1, end: 0, duration: 500.ms),
                actions: [
                  badges.Badge(
                    position: badges.BadgePosition.topEnd(top: -1, end: -1),
                    badgeStyle: const badges.BadgeStyle(badgeColor: Colors.red),
                    showBadge: (_requestCount > 0),
                    badgeContent: Text(_requestCount.toString()),
                    badgeAnimation: const badges.BadgeAnimation.slide(
                      animationDuration: Duration(seconds: 1),
                      colorChangeAnimationDuration: Duration(seconds: 1),
                      loopAnimation: false,
                      curve: Curves.fastOutSlowIn,
                      colorChangeAnimationCurve: Curves.easeInCubic,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications),
                      onPressed: () async {
                        final requests = await ref
                            .read(scheduleProvider.notifier)
                            .fetchScheduleRequests();
                        if (context.mounted) {
                          showScheduleRequestsDialog(context, requests, ref);
                        }
                      },
                    ),
                  ),
                ],
              ),
              body: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Theme.of(context).colorScheme.surface,
                      Theme.of(context).colorScheme.surface.withOpacity(0.8),
                    ],
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.05, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: pages[_currentIndex],
                ),
              ),
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                items: [
                  _buildNavItem(
                      Icons.inventory, 'Inventory', 0, context, _currentIndex),
                  _buildNavItem(Icons.calendar_today, 'Scheduling', 1, context,
                      _currentIndex),
                  if (fourthNavButton)
                    _buildNavItem(
                        Icons.category, 'Manage', 2, context, _currentIndex),
                  if (empfourthNavButton)
                    _buildNavItem(
                        Icons.factory, 'Machines', 2, context, _currentIndex),
                  _buildNavItem(
                      Icons.person,
                      'Profile',
                      (fourthNavButton || empfourthNavButton) ? 3 : 2,
                      context,
                      _currentIndex),
                ],
                selectedItemColor: Theme.of(context).colorScheme.primary,
                unselectedItemColor: Colors.grey,
                showUnselectedLabels: true,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Theme.of(context).colorScheme.surface,
                elevation: 0,
              ).animate().fade(duration: 500.ms).slide(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                  duration: 500.ms,
                  curve: Curves.easeOutQuad),
            );
          },
          error: (error, stackTrace) => const Scaffold(
              body: ProviderParams(error: 'Failed to load permissions')),
          loading: () => Scaffold(
            body: Center(
                child: Icon(
              Icons.restaurant,
              size: MediaQuery.of(context).size.height * 0.25,
              color: Theme.of(context).colorScheme.primary,
            )),
          ),
        );
      },
    );
  }
}
