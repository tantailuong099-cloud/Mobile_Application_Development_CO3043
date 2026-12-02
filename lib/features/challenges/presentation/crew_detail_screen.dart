import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/config/api_config.dart';
import '../../../data/models/challenge_model.dart';
import '../../../data/models/crew_model.dart';
import '../../../data/models/post_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/crew_provider.dart';
import '../../timeline/providers/timeline_provider.dart';
import '../providers/challenge_provider.dart';

class CrewDetailScreen extends ConsumerStatefulWidget {
  final String groupId;

  const CrewDetailScreen({super.key, required this.groupId});

  @override
  ConsumerState<CrewDetailScreen> createState() => _CrewDetailScreenState();
}

class _CrewDetailScreenState extends ConsumerState<CrewDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    ref.read(challengeProvider.notifier).loadTodayChallenges(widget.groupId);
    ref.read(timelineProvider.notifier).loadTimeline(widget.groupId, refresh: true);
  }

  void _showCreateChallengeDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'New Challenge Prompt',
          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set today\'s prompt for your crew photos (e.g. "Your desk right now", "Morning drink"):',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Enter prompt here...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final prompt = controller.text.trim();
              if (prompt.isEmpty) return;
              Navigator.pop(ctx);
              final newCh = await ref.read(challengeProvider.notifier).createChallenge(widget.groupId, prompt);
              if (newCh != null && mounted) {
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Challenge created! Ready for photos.'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            child: const Text('Create Prompt'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crewState = ref.watch(crewProvider);
    final challengeState = ref.watch(challengeProvider);
    final timelineState = ref.watch(timelineProvider);
    final currentUser = ref.watch(authProvider).user;

    final crew = crewState.crews.firstWhere(
      (c) => c.id == widget.groupId,
      orElse: () => crewState.selectedCrew != null && crewState.selectedCrew!.id == widget.groupId
          ? crewState.selectedCrew!
          : CrewModel(
              id: widget.groupId,
              name: 'Crew',
              role: 'MEMBER',
              memberCount: 1,
              maxMembers: 50,
            ),
    );

    final activeChallenge = challengeState.activeChallenge;
    final posts = timelineState.posts;
    final userAlreadyPosted = currentUser != null && posts.any((p) => p.author.id == currentUser.id);
    final isOwner = crew.role == 'OWNER' || (currentUser != null && crew.ownerId == currentUser.id);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          tooltip: 'Navigate up',
          onPressed: () => context.pop(),
        ),
        title: Text(
          crew.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Frame',
            onPressed: _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Crew Settings',
            onPressed: () => context.push('/crews/${crew.id}/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        backgroundColor: AppTheme.cardColor,
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Active Challenge Hero Card
              if (activeChallenge != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.primaryColor.withOpacity(0.35)),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.flash_on_rounded, size: 12, color: AppTheme.primaryColor),
                                SizedBox(width: 4),
                                Text(
                                  'Today\'s prompt',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${posts.length}/${crew.membersCount} submitted',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        activeChallenge.prompt,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.3,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ] else ...[
                // Empty Challenge State
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.wb_incandescent_outlined, size: 32, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No Prompt For Today Yet',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isOwner
                            ? 'Set today\'s single prompt for your crew to snap.'
                            : 'Waiting for your crew owner to set today\'s prompt.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                      ),
                      if (isOwner) ...[
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Create Prompt'),
                          onPressed: () => _showCreateChallengeDialog(context),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // Section header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    header: true,
                    child: const Text(
                      'Daily Moments',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  if (activeChallenge == null && isOwner)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () => _showCreateChallengeDialog(context),
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: AppTheme.primaryColor),
                      label: const Text(
                        'New Prompt',
                        style: TextStyle(fontSize: 12, color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Daily Frame Grid or Give-to-Get Lock Banner (FR-FEED-01 / FR-PRIV-01)
              if (activeChallenge != null && !userAlreadyPosted)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: AppTheme.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_outline_rounded, size: 32, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Give-to-Get Locked',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Submit your photo for today\'s prompt to unlock ${crew.name}\'s photos (${posts.length}/${crew.membersCount} shared so far).',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                      ),
                    ],
                  ),
                )
              else
                _buildDailyFrameGrid(posts, crew.membersCount, crew, activeChallenge),
              const SizedBox(height: 24),

              // Bottom Sticky Action Button
              if (activeChallenge != null)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: userAlreadyPosted ? AppTheme.surfaceColor : AppTheme.primaryColor,
                    foregroundColor: userAlreadyPosted ? AppTheme.textPrimary : AppColors.buttonDarkText,
                    side: userAlreadyPosted ? const BorderSide(color: AppTheme.borderColor) : null,
                  ),
                  icon: Icon(userAlreadyPosted ? Icons.cached_rounded : Icons.camera_alt_rounded),
                  label: Text(userAlreadyPosted ? 'Retake Today\'s Snap' : 'Take Today\'s Snap'),
                  onPressed: () {
                    context.push('/camera?groupId=${crew.id}&challengeId=${activeChallenge.id}&isReplace=$userAlreadyPosted');
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyFrameGrid(
    List<PostModel> posts,
    int totalMembers,
    CrewModel crew,
    DailyChallengeModel? activeChallenge,
  ) {
    final gridCount = totalMembers > posts.length ? totalMembers : posts.length;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gridCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.76, // BeReal-like vertical photo card ratio
      ),
      itemBuilder: (context, index) {
        if (index < posts.length) {
          final post = posts[index];
          return _buildPostCard(post);
        } else {
          return _buildWaitingCard(index + 1);
        }
      },
    );
  }

  Widget _buildPostCard(PostModel post) {
    final imageUrl = ApiConfig.resolveImageUrl(post.imagePath);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        context.push('/submission/${post.id}', extra: post);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppTheme.surfaceColor,
                child: const Center(
                  child: Icon(Icons.broken_image_rounded, color: AppTheme.textSecondary, size: 32),
                ),
              ),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: AppTheme.surfaceColor,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryColor),
                  ),
                );
              },
            ),

            // Top right reaction pill (48x48dp minimum touch target)
            Positioned(
              top: 4,
              right: 4,
              child: Semantics(
                button: true,
                label: '${post.hasReacted ? 'Remove heart' : 'Add heart'} for ${post.authorName}, ${post.reactionCount} reactions',
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    ref.read(timelineProvider.notifier).toggleReaction(
                          groupId: widget.groupId,
                          postId: post.id,
                          currentReaction: post.hasReacted,
                        );
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.72),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: post.hasReacted
                                ? AppTheme.coralColor
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              post.hasReacted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 16,
                              color: post.hasReacted ? AppTheme.coralColor : Colors.white,
                            ),
                            if (post.reactionCount > 0) ...[
                              const SizedBox(width: 4),
                              Text(
                                '${post.reactionCount}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom gradient scrim & metadata
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.85),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (post.caption != null && post.caption!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        post.caption!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaitingCard(int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_empty_rounded,
              color: AppTheme.textSecondary,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Waiting...',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Friend not posted yet',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
