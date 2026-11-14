import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_theme.dart';
import '../../challenges/providers/challenge_provider.dart';

class DayChallengesScreen extends ConsumerStatefulWidget {
  final String groupId;
  final String date; // YYYY-MM-DD

  const DayChallengesScreen({
    super.key,
    required this.groupId,
    required this.date,
  });

  @override
  ConsumerState<DayChallengesScreen> createState() => _DayChallengesScreenState();
}

class _DayChallengesScreenState extends ConsumerState<DayChallengesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(challengeProvider.notifier).loadChallengesForDate(widget.groupId, widget.date);
    });
  }

  @override
  Widget build(BuildContext context) {
    final challengeState = ref.watch(challengeProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Challenges for ${widget.date}'),
      ),
      body: challengeState.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : challengeState.dateChallenges.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.event_busy_rounded, size: 54, color: AppTheme.textSecondary),
                      const SizedBox(height: 16),
                      Text(
                        'No challenges found for ${widget.date}',
                        style: const TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: challengeState.dateChallenges.length,
                  itemBuilder: (context, index) {
                    final ch = challengeState.dateChallenges[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppTheme.borderColor),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceColor,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    ch.challengeDate,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ch.prompt,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            if (ch.description != null && ch.description!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                ch.description!,
                                style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
