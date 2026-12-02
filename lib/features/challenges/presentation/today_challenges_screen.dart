import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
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
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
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
                          // Single daily prompt card (FR-CHALLENGE-01 / Report Table 14)
                          Card(
                            margin: const EdgeInsets.only(bottom: 16),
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
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryColor.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Today\'s prompt',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryColor,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(Icons.schedule_rounded, size: 15, color: AppTheme.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${_todayUtcDate()} UTC',
                                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    activeChallenge.prompt,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                      letterSpacing: -0.3,
                                      height: 1.3,
                                    ),
                                  ),
                                  if (activeChallenge.description != null &&
                                      activeChallenge.description!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      activeChallenge.description!,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.4,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),

                                  // Submission & Give-to-Get state banner (Report 6.1, NFR-A11Y-01)
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: activeChallenge.isSubmitted
                                          ? AppTheme.successColor.withOpacity(0.12)
                                          : AppTheme.surfaceColor,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: activeChallenge.isSubmitted
                                            ? AppTheme.successColor.withOpacity(0.4)
                                            : AppTheme.borderColor,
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
                                              ? AppTheme.successColor
                                              : AppTheme.primaryColor,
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
                                                  fontWeight: FontWeight.w700,
                                                  color: activeChallenge.isSubmitted
                                                      ? AppTheme.successColor
                                                      : AppTheme.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                activeChallenge.isSubmitted
                                                    ? 'You can now view today\'s photos from ${selectedCrew.name}.'
                                                    : 'Submit your photo for today to unlock your crew\'s photos.',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.textSecondary,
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

                                  ElevatedButton.icon(
                                    icon: Icon(
                                      activeChallenge.isSubmitted
                                          ? Icons.cached_rounded
                                          : Icons.camera_alt_rounded,
                                    ),
                                    label: Text(
                                      activeChallenge.isSubmitted
                                          ? 'Replace Today\'s Photo'
                                          : 'Submit Today\'s Photo',
                                    ),
                                    onPressed: () {
                                      ref.read(challengeProvider.notifier).selectChallenge(activeChallenge);
                                      context.push(
                                        '/camera?groupId=${selectedCrew.id}&challengeId=${activeChallenge.id}&isReplace=${activeChallenge.isSubmitted}',
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.grid_view_rounded),
                                    label: const Text('Open Crew Feed'),
                                    onPressed: () {
                                      ref.read(challengeProvider.notifier).selectChallenge(activeChallenge);
                                      context.push('/crews/${selectedCrew.id}');
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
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
