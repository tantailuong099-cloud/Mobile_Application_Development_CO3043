import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/neon_tokens.dart';
import '../../../core/widgets/neon_border.dart';
import '../../home/presentation/widgets/create_crew_sheet.dart';
import '../../home/presentation/widgets/join_crew_sheet.dart';
import '../../home/providers/crew_provider.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    HapticFeedback.selectionClick();
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/timeline');
        break;
      case 2:
        context.go('/crews');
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
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(NeonTokens.space12),
        child: NeonBorder(
          duration: MotionTokens.neonSheet,
          radius: NeonTokens.radiusCard,
          fillColor: NeonTokens.surface,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: const Text(
                'Manage Circles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pop(ctx);
                CreateCrewSheet.show(context);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.group_add_rounded, color: AppTheme.primaryColor, size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Create New Crew', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          SizedBox(height: 2),
                          Text('Start your own circle and invite friends', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pop(ctx);
                JoinCrewSheet.show(context);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHighlight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.vpn_key_rounded, color: AppTheme.textPrimary, size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Join with Invite Code', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          SizedBox(height: 2),
                          Text('Enter an 8-character code shared by friend', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCrew = ref.watch(crewProvider.select((s) => s.selectedCrew));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        titleSpacing: 16,
        elevation: 0,
        backgroundColor: AppTheme.backgroundColor,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.camera_alt_rounded, color: AppTheme.primaryColor, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'Daily Crew',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            if (selectedCrew != null) ...[
              const SizedBox(width: 10),
              Flexible(
                child: Semantics(
                  button: true,
                  label: 'Selected crew ${selectedCrew.name}. Tap to switch crew.',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => context.go('/crews'),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.groups_rounded, size: 16, color: AppTheme.primaryColor),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              selectedCrew.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (currentIndex == 2)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                iconSize: 22,
                style: IconButton.styleFrom(
                  backgroundColor: NeonTokens.surface,
                  minimumSize: const Size(48, 48),
                  side: const BorderSide(color: NeonTokens.borderIdle),
                ),
                icon: const Icon(Icons.add_rounded, color: NeonTokens.neonCyan),
                tooltip: 'New / Join Crew',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _showAddCrewOptions(context);
                },
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: PageTransitionSwitcher(
          duration: MotionTokens.page,
          transitionBuilder: (child, animation, secondaryAnimation) {
            return FadeThroughTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              fillColor: NeonTokens.background,
              child: child,
            );
          },
          child: KeyedSubtree(
            key: ValueKey<int>(currentIndex),
            child: child,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: NeonTokens.background,
          border: Border(
            top: BorderSide(color: NeonTokens.borderIdle, width: 1.0),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Home', context),
                _buildNavItem(1, Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Timeline', context),
                _buildNavItem(2, Icons.people_outline_rounded, Icons.people_rounded, 'Crew', context),
                _buildNavItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profile', context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
    BuildContext context,
  ) {
    final isSelected = currentIndex == index;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label tab',
      child: InkWell(
        onTap: () => _onItemTapped(context, index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: MotionTokens.fast,
          curve: MotionTokens.standard,
          constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? NeonTokens.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 22,
                color: isSelected ? NeonTokens.neonCyan : NeonTokens.textSecondary,
                shadows: isSelected
                    ? [
                        Shadow(
                          color: NeonTokens.neonCyan.withValues(alpha: 0.75),
                          blurRadius: NeonTokens.glowBlur,
                        ),
                      ]
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected
                      ? NeonTokens.weightHeading
                      : NeonTokens.weightBody,
                  color: isSelected ? NeonTokens.neonCyan : NeonTokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
