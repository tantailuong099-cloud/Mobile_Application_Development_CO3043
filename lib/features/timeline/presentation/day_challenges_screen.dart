import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/api_config.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/neon_tokens.dart';
import '../../../core/widgets/develop_photo.dart';
import '../../../core/widgets/neon_card.dart';
import '../../../core/widgets/neon_loading.dart';
import '../../../data/models/challenge_model.dart';
import '../../../data/models/crew_model.dart';
import '../../../data/models/post_model.dart';
import '../../challenges/providers/challenge_provider.dart';
import '../../home/providers/crew_provider.dart';
import '../providers/timeline_provider.dart';
import 'submission_detail_screen.dart';

class _CrewDayEntry {
  final CrewModel crew;
  final DailyChallengeModel? challenge;
  final List<PostModel> posts;

  _CrewDayEntry({
    required this.crew,
    this.challenge,
    this.posts = const [],
  });
}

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
  bool _isLoading = true;
  String? _error;
  List<_CrewDayEntry> _entries = [];
  String? _expandedCrewId;

  @override
  void initState() {
    super.initState();
    _expandedCrewId = widget.groupId.isNotEmpty ? widget.groupId : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDayData();
    });
  }

  Future<void> _loadDayData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      var crews = ref.read(crewProvider).crews;
      if (crews.isEmpty) {
        await ref.read(crewProvider.notifier).loadCrews();
        crews = ref.read(crewProvider).crews;
      }

      if (crews.isEmpty) {
        setState(() {
          _entries = [];
          _isLoading = false;
        });
        return;
      }

      final challengeRepo = ref.read(challengeRepositoryProvider);
      final postRepo = ref.read(postRepositoryProvider);

      final results = await Future.wait(
        crews.map((crew) async {
          DailyChallengeModel? dayChallenge;
          List<PostModel> dayPosts = [];
          try {
            final challenges = await challengeRepo.getChallengesForDate(crew.id, widget.date);
            if (challenges.isNotEmpty) {
              dayChallenge = challenges.first;
            }
          } catch (_) {}
          try {
            final timeline = await postRepo.getTimeline(
              groupId: crew.id,
              date: widget.date,
              limit: 20,
            );
            dayPosts = timeline.items;
          } catch (_) {}

          return _CrewDayEntry(
            crew: crew,
            challenge: dayChallenge,
            posts: dayPosts,
          );
        }),
      );

      if (!mounted) return;
      setState(() {
        _entries = results;
        _expandedCrewId ??= results.first.crew.id;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTokens.background,
      appBar: AppBar(
        title: Text('Snaps • ${widget.date}'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: NeonLoading())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(NeonTokens.space24),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: NeonTokens.error),
                      ),
                    ),
                  )
                : _entries.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.event_busy_rounded,
                              size: 54,
                              color: NeonTokens.textSecondary,
                            ),
                            const SizedBox(height: NeonTokens.space16),
                            Text(
                              'No crews or challenges found for ${widget.date}',
                              style: const TextStyle(
                                fontSize: 16,
                                color: NeonTokens.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: NeonTokens.neonCyan,
                        backgroundColor: NeonTokens.surface,
                        onRefresh: _loadDayData,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(NeonTokens.space16),
                          itemCount: _entries.length,
                          separatorBuilder: (_, __) => const SizedBox(height: NeonTokens.space16),
                          itemBuilder: (context, index) {
                            final entry = _entries[index];
                            final isExpanded = _expandedCrewId == entry.crew.id;
                            return _buildCrewDayCard(entry, isExpanded);
                          },
                        ),
                      ),
      ),
    );
  }

  Widget _buildCrewDayCard(_CrewDayEntry entry, bool isExpanded) {
    final challengeTitle = entry.challenge?.prompt ?? 'No challenge recorded for this day';

    return NeonCard(
      animate: isExpanded,
      padding: const EdgeInsets.all(NeonTokens.space16),
      onTap: () {
        setState(() {
          _expandedCrewId = isExpanded ? null : entry.crew.id;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, size: 18, color: NeonTokens.neonCyan),
              const SizedBox(width: NeonTokens.space8),
              Expanded(
                child: Text(
                  entry.crew.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: NeonTokens.weightHeading,
                    color: NeonTokens.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: NeonTokens.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: NeonTokens.borderIdle),
                ),
                child: Text(
                  '${entry.posts.length} photos',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: NeonTokens.weightMetric,
                    color: NeonTokens.neonGreen,
                  ),
                ),
              ),
              const SizedBox(width: NeonTokens.space8),
              Icon(
                isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                color: NeonTokens.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: NeonTokens.space8),
          Text(
            challengeTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: NeonTokens.weightBody,
              color: NeonTokens.textSecondary,
              height: 1.35,
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: NeonTokens.space16),
            if (entry.posts.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(NeonTokens.space16),
                decoration: BoxDecoration(
                  color: NeonTokens.background,
                  borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
                  border: Border.all(color: NeonTokens.borderIdle),
                ),
                child: const Text(
                  'No photos were posted in this crew on this date.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: NeonTokens.textSecondary, fontSize: 13),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entry.posts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: NeonTokens.space12,
                  crossAxisSpacing: NeonTokens.space12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, idx) {
                  final post = entry.posts[idx];
                  final imageUrl = ApiConfig.resolveImageUrl(post.imagePath);
                  final tile = OpenContainer(
                    transitionDuration: MotionTokens.page,
                    closedColor: NeonTokens.background,
                    openColor: NeonTokens.background,
                    closedElevation: 0,
                    openElevation: 0,
                    closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
                      side: const BorderSide(color: NeonTokens.borderIdle),
                    ),
                    openBuilder: (_, __) => SubmissionDetailScreen(post: post),
                    closedBuilder: (_, openContainer) => InkWell(
                      onTap: openContainer,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DevelopPhoto(
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image_rounded, color: NeonTokens.textSecondary),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    NeonTokens.background.withValues(alpha: 0.85),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    post.authorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: NeonTokens.textPrimary,
                                      fontSize: 12,
                                      fontWeight: NeonTokens.weightHeading,
                                    ),
                                  ),
                                  if (post.caption != null && post.caption!.isNotEmpty)
                                    Text(
                                      post.caption!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: NeonTokens.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  final disableAnimations =
                      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
                  if (disableAnimations) return tile;
                  return tile
                      .animate(delay: MotionTokens.stagger * idx)
                      .fadeIn(duration: MotionTokens.normal, curve: MotionTokens.standard)
                      .slideY(begin: 0.15, end: 0, curve: MotionTokens.standard);
                },
              ),
          ],
        ],
      ),
    );
  }
}
