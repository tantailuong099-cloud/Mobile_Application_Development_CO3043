import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/models/crew_model.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChallenges();
    });
  }

  void _loadChallenges() {
    final selectedCrew = ref.read(crewProvider).selectedCrew;
    if (selectedCrew != null) {
      ref.read(challengeProvider.notifier).loadTodayChallenges(selectedCrew.id);
    }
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

    if (selectedCrew == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.group_off_rounded, size: 56, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              const Text(
                'No Crew Selected',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select or create a crew from the Crews tab first.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Go to Crews'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        backgroundColor: AppTheme.cardColor,
        onRefresh: () async => _loadChallenges(),
        child: challengeState.isLoading && challengeState.todayChallenges.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
            : challengeState.todayChallenges.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(32),
                    children: [
                      const SizedBox(height: 60),
                      const Center(
                        child: Icon(Icons.wb_sunny_outlined, size: 64, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'No Challenges For Today Yet',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Challenges are generated at midnight UTC. Check back soon!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: challengeState.todayChallenges.length,
                    itemBuilder: (context, index) {
                      final challenge = challengeState.todayChallenges[index];
                      return Card(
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
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'TODAY\'S PROMPT',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryColor,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.timer_outlined, size: 16, color: AppTheme.textSecondary),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'Until 23:59 UTC',
                                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                challenge.prompt,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              if (challenge.description != null && challenge.description!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  challenge.description!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                      ),
                                      icon: const Icon(Icons.camera_alt_rounded),
                                      label: const Text('Take Photo'),
                                      onPressed: () {
                                        ref.read(challengeProvider.notifier).selectChallenge(challenge);
                                        context.push('/camera?groupId=${selectedCrew.id}&challengeId=${challenge.id}');
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  IconButton.filledTonal(
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppTheme.surfaceColor,
                                      padding: const EdgeInsets.all(14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: const Icon(Icons.grid_view_rounded, color: AppTheme.textPrimary),
                                    tooltip: 'Daily Frame',
                                    onPressed: () {
                                      ref.read(challengeProvider.notifier).selectChallenge(challenge);
                                      context.push('/crews/${selectedCrew.id}');
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
