import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/neon_tokens.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/widgets/neon_card.dart';
import '../../../core/widgets/neon_loading.dart';
import '../../../core/widgets/neon_text_field.dart';
import '../../../core/widgets/streak_flame.dart';
import '../../../data/models/crew_model.dart';
import '../../home/presentation/widgets/create_crew_sheet.dart';
import '../../home/presentation/widgets/join_crew_sheet.dart';
import '../../home/providers/crew_provider.dart';
import '../providers/challenge_provider.dart';

class TodayChallengesScreen extends ConsumerStatefulWidget {
  const TodayChallengesScreen({super.key});

  @override
  ConsumerState<TodayChallengesScreen> createState() => _TodayChallengesScreenState();
}

class _TodayChallengesScreenState extends ConsumerState<TodayChallengesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final crewNotifier = ref.read(crewProvider.notifier);
      if (ref.read(crewProvider).crews.isEmpty) {
        await crewNotifier.loadCrews();
      }
      if (mounted) {
        _loadChallenges();
      }
    });
  }

  void _loadChallenges() {
    final selectedCrew = ref.read(crewProvider).selectedCrew;
    if (selectedCrew != null) {
      ref.read(challengeProvider.notifier).loadTodayChallenges(selectedCrew.id);
    }
  }

  String _todayUtcDate() {
    return DateTime.now().toUtc().toIso8601String().split('T').first;
  }

  void _showOwnerChallengeDialog(String groupId, {String? initialPrompt}) {
    final controller = TextEditingController(text: initialPrompt ?? '');
    DateTime selectedDate = DateTime.now().toUtc();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dateStr = selectedDate.toIso8601String().split('T').first;
          return AlertDialog(
            backgroundColor: NeonTokens.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NeonTokens.radiusCard),
              side: const BorderSide(color: NeonTokens.borderIdle),
            ),
            title: const Text(
              'Set Daily Challenge',
              style: TextStyle(
                color: NeonTokens.textPrimary,
                fontWeight: NeonTokens.weightHeading,
                fontSize: 18,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'One challenge per day for your crew:',
                  style: TextStyle(fontSize: 13, color: NeonTokens.textSecondary),
                ),
                const SizedBox(height: NeonTokens.space12),
                InkWell(
                  borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().toUtc(),
                      lastDate: DateTime.now().toUtc().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(NeonTokens.space12),
                    decoration: BoxDecoration(
                      color: NeonTokens.background,
                      borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
                      border: Border.all(color: NeonTokens.borderIdle),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 16, color: NeonTokens.neonCyan),
                        const SizedBox(width: NeonTokens.space8),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            color: NeonTokens.textPrimary,
                            fontWeight: NeonTokens.weightMetric,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Pick Date',
                          style: TextStyle(
                            color: NeonTokens.neonCyan,
                            fontSize: 12,
                            fontWeight: NeonTokens.weightHeading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: NeonTokens.space12),
                NeonTextField(
                  controller: controller,
                  hintText: 'Enter challenge prompt...',
                  maxLines: 2,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: NeonTokens.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final prompt = controller.text.trim();
                  if (prompt.isEmpty) return;
                  Navigator.pop(ctx);
                  final created = await ref.read(challengeProvider.notifier).createChallenge(
                        groupId,
                        prompt,
                        date: dateStr,
                      );
                  if (created != null && mounted) {
                    _loadChallenges();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Challenge set for $dateStr!')),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crewState = ref.watch(crewProvider);
    final challengeState = ref.watch(challengeProvider);
    final selectedCrew = crewState.selectedCrew;

    // Listen to crew change
    ref.listen<CrewModel?>(
      crewProvider.select((s) => s.selectedCrew),
      (prev, next) {
        if (next != null && (prev == null || prev.id != next.id)) {
          ref.read(challengeProvider.notifier).loadTodayChallenges(next.id);
        }
      },
    );

    if (crewState.isLoading && crewState.crews.isEmpty) {
      return const Center(child: NeonLoading());
    }

    if (selectedCrew == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.group_outlined, size: 56, color: AppTheme.primaryColor),
              const SizedBox(height: 16),
              const Text(
                'No Crew Selected',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create a private crew or join with an 8-character invite code to see today\'s daily prompt.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a Crew'),
                onPressed: () => CreateCrewSheet.show(context),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.vpn_key_outlined),
                label: const Text('Join with Invite Code'),
                onPressed: () => JoinCrewSheet.show(context),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/crews'),
                child: const Text('Manage Crews'),
              ),
            ],
          ),
        ),
      );
    }

    final activeChallenge = challengeState.activeChallenge;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        backgroundColor: AppTheme.cardColor,
        onRefresh: () async => _loadChallenges(),
        child: challengeState.isLoading && activeChallenge == null
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildChallengeSkeleton(),
                ],
              )
            : challengeState.errorMessage != null && activeChallenge == null
                ? ListView(
                    padding: const EdgeInsets.all(28),
                    children: [
                      const SizedBox(height: 48),
                      const Center(
                        child: Icon(Icons.cloud_off_rounded, size: 56, color: AppTheme.coralColor),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Could Not Load Today\'s Prompt',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        challengeState.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                        onPressed: _loadChallenges,
                      ),
                    ],
                  )
                : activeChallenge == null
                    ? ListView(
                        padding: const EdgeInsets.all(28),
                        children: [
                          const SizedBox(height: 48),
                          const Center(
                            child: Icon(Icons.wb_sunny_outlined, size: 64, color: AppTheme.primaryColor),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'No Prompt For Today Yet',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'A single daily prompt is prepared per crew each UTC day. Check back soon or open Crew to refresh.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary, height: 1.4),
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Refresh'),
                            onPressed: _loadChallenges,
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          // Single daily prompt card (NeonCard + flip reveal)
                          RepaintBoundary(
                            child: NeonCard(
                              padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: NeonTokens.background,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: NeonTokens.neonCyan),
                                      ),
                                      child: const Text(
                                        'Today\'s prompt',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: NeonTokens.weightHeading,
                                          color: NeonTokens.neonCyan,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    StreakFlame(streakDays: activeChallenge.isSubmitted ? 1 : 0, size: 22),
                                    const SizedBox(width: NeonTokens.space8),
                                    Text(
                                      _todayUtcDate(),
                                      style: const TextStyle(fontSize: 12, color: NeonTokens.textSecondary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  activeChallenge.prompt,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: NeonTokens.weightHeading,
                                    color: NeonTokens.textPrimary,
                                    letterSpacing: -0.3,
                                    height: 1.3,
                                  ),
                                ),
                                if (selectedCrew.role == 'OWNER') ...[
                                  const SizedBox(height: NeonTokens.space8),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () => _showOwnerChallengeDialog(
                                        selectedCrew.id,
                                        initialPrompt: activeChallenge.prompt,
                                      ),
                                      icon: const Icon(Icons.edit_calendar_rounded, size: 16, color: NeonTokens.neonPink),
                                      label: const Text(
                                        'Owner: Set Daily Challenge',
                                        style: TextStyle(
                                          color: NeonTokens.neonPink,
                                          fontSize: 13,
                                          fontWeight: NeonTokens.weightHeading,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (activeChallenge.description != null &&
                                    activeChallenge.description!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    activeChallenge.description!,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: NeonTokens.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),

                                // Submission & Give-to-Get state banner
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: NeonTokens.background,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: activeChallenge.isSubmitted
                                          ? NeonTokens.neonGreen
                                          : NeonTokens.borderIdle,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        activeChallenge.isSubmitted
                                            ? Icons.lock_open_rounded
                                            : Icons.lock_outline_rounded,
                                        size: 20,
                                        color: activeChallenge.isSubmitted
                                            ? NeonTokens.neonGreen
                                            : NeonTokens.neonCyan,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              activeChallenge.isSubmitted
                                                  ? 'Submitted • Give-to-Get Unlocked'
                                                  : 'Not Submitted • Give-to-Get Locked',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: NeonTokens.weightHeading,
                                                color: activeChallenge.isSubmitted
                                                    ? NeonTokens.neonGreen
                                                    : NeonTokens.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              activeChallenge.isSubmitted
                                                  ? 'You can now view today\'s photos from ${selectedCrew.name}.'
                                                  : 'Submit your photo for today to unlock your crew\'s photos.',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: NeonTokens.textSecondary,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                NeonButton(
                                  icon: activeChallenge.isSubmitted
                                      ? Icons.cached_rounded
                                      : Icons.camera_alt_rounded,
                                  label: activeChallenge.isSubmitted
                                      ? 'Replace Today\'s Photo'
                                      : 'Submit Today\'s Photo',
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    ref.read(challengeProvider.notifier).selectChallenge(activeChallenge);
                                    context.push(
                                      '/camera?groupId=${selectedCrew.id}&challengeId=${activeChallenge.id}&isReplace=${activeChallenge.isSubmitted}',
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),
                                NeonButton(
                                  isPrimary: false,
                                  icon: Icons.grid_view_rounded,
                                  label: 'Open Crew Feed',
                                  onPressed: () {
                                    ref.read(challengeProvider.notifier).selectChallenge(activeChallenge);
                                    context.push('/crews/${selectedCrew.id}');
                                  },
                                ),
                              ],
                            ),
                          ),
                          )
                              .animate()
                              .flipV(
                                begin: -0.08,
                                end: 0,
                                duration: MotionTokens.page,
                                curve: MotionTokens.standard,
                              )
                              .fadeIn(duration: MotionTokens.normal),
                        ],
                      ),
      ),
    );
  }

  Widget _buildChallengeSkeleton() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 110,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 96,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 220,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
