import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../home/providers/crew_provider.dart';
import '../../home/presentation/widgets/create_crew_sheet.dart';
import '../../home/presentation/widgets/join_crew_sheet.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/challenges');
        break;
      case 2:
        context.go('/timeline');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  void _showAddCrewOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        decoration: const BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Crew Options',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.group_add_rounded, color: AppTheme.primaryColor),
              ),
              title: const Text('Create a New Crew', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Start your own circle and invite friends', style: TextStyle(fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                CreateCrewSheet.show(context);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.vpn_key_rounded, color: AppTheme.textPrimary),
              ),
              title: const Text('Join an Existing Crew', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Use a code shared by your friend', style: TextStyle(fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                JoinCrewSheet.show(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crewState = ref.watch(crewProvider);
    final selectedCrew = crewState.selectedCrew;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            InkWell(
              onTap: () {
                if (selectedCrew != null) {
                  context.push('/crews/${selectedCrew.id}');
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (selectedCrew != null)
              PopupMenuButton<String>(
                color: AppTheme.cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppTheme.borderColor),
                ),
                onSelected: (crewId) {
                  final chosen = crewState.crews.firstWhere((c) => c.id == crewId);
                  ref.read(crewProvider.notifier).selectCrew(chosen);
                },
                itemBuilder: (ctx) {
                  return crewState.crews.map((c) {
                    final isSel = c.id == selectedCrew.id;
                    return PopupMenuItem<String>(
                      value: c.id,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              c.name,
                              style: TextStyle(
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                color: isSel ? AppTheme.primaryColor : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (isSel)
                            const Icon(Icons.check_rounded, color: AppTheme.primaryColor, size: 18),
                        ],
                      ),
                    );
                  }).toList();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedCrew.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
              )
            else
              const Text(
                'Daily Crew',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifications',
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 28),
            tooltip: 'Add / Join Crew',
            onPressed: () => _showAddCrewOptions(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: child,
      floatingActionButton: selectedCrew != null
          ? FloatingActionButton(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.black,
              shape: const CircleBorder(),
              elevation: 4,
              tooltip: 'Snap for ${selectedCrew.name}',
              onPressed: () {
                context.push('/crews/${selectedCrew.id}');
              },
              child: const Icon(Icons.camera_alt_rounded, size: 28),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.cardColor,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        currentIndex: currentIndex,
        onTap: (index) => _onItemTapped(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline_rounded),
            activeIcon: Icon(Icons.people_rounded),
            label: 'Crews',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_fire_department_outlined),
            activeIcon: Icon(Icons.local_fire_department_rounded),
            label: 'Today',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month_rounded),
            label: 'Timeline',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
