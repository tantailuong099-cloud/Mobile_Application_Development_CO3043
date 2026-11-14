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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('New Challenge Prompt', style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set a prompt for today\'s crew photos (e.g. "Your desk right now", "Morning drink"):',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Enter challenge prompt...',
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
            child: const Text('Create'),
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
      orElse: () => crewState.selectedCrew ?? CrewModel(id: widget.groupId, name: 'Crew', role: 'MEMBER', memberCount: 1, maxMembers: 5, ownerId: ''),
    );

    final todayChallenges = challengeState.todayChallenges;
    final activeChallenge = challengeState.selectedChallenge ?? (todayChallenges.isNotEmpty ? todayChallenges.first : null);

    // Filter posts for this active challenge
    final posts = activeChallenge != null
        ? timelineState.posts.where((p) => p.challengeId == activeChallenge.id).toList()
        : timelineState.posts;

    final userAlreadyPosted = currentUser != null && posts.any((p) => p.userId == currentUser.id);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(crew.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task_rounded, color: AppTheme.primaryColor),
            tooltip: 'New Challenge',
            onPressed: () => _showCreateChallengeDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Manage Crew',
            onPressed: () => context.push('/crews/${crew.id}/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        backgroundColor: AppTheme.cardColor,
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Crew Info Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.groups_rounded, color: AppTheme.primaryColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            crew.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${crew.membersCount}/${crew.maxMembers} members • Private circle',
                            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: AppTheme.primaryColor),
                      tooltip: 'Crew Settings',
                      onPressed: () => context.push('/crews/${crew.id}/settings'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Active Challenge Header
              if (activeChallenge != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'DAILY FRAME',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Text(
                            '${posts.length}/${crew.membersCount} submitted',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        activeChallenge.prompt,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.wb_incandescent_outlined, size: 40, color: AppTheme.primaryColor),
                      const SizedBox(height: 12),
                      const Text(
                        'No Active Challenge Yet',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Create a challenge prompt for your crew to snap today!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create New Challenge'),
                        onPressed: () => _showCreateChallengeDialog(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Daily Frame Grid
              _buildDailyFrameGrid(posts, crew.membersCount, crew, activeChallenge),
              const SizedBox(height: 24),

              // Bottom Action Button
              if (activeChallenge != null)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: userAlreadyPosted ? AppTheme.surfaceColor : AppTheme.primaryColor,
                    foregroundColor: userAlreadyPosted ? AppTheme.textPrimary : Colors.black,
                  ),
                  icon: Icon(userAlreadyPosted ? Icons.cached_rounded : Icons.camera_alt_rounded),
                  label: Text(userAlreadyPosted ? 'Replace Your Photo' : 'Add Your Photo'),
                  onPressed: () {
                    context.push('/camera?groupId=${crew.id}&challengeId=${activeChallenge.id}&isReplace=$userAlreadyPosted');
                  },
                )
              else
                OutlinedButton.icon(
                  icon: const Icon(Icons.add_task_rounded),
                  label: const Text('Create Challenge to Start Snapping'),
                  onPressed: () => _showCreateChallengeDialog(context),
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
    // Generate grid items: posts first, then waiting placeholders up to total members (or minimum 2)
    final gridCount = totalMembers > posts.length ? totalMembers : posts.length;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gridCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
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
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        context.push('/submission/${post.id}', extra: post);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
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
                  child: Icon(Icons.broken_image_rounded, color: AppTheme.textSecondary, size: 36),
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

            // Bottom gradient
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black87],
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

            // Top right heart reaction
            Positioned(
              top: 8,
              right: 8,
              child: InkWell(
                onTap: () {
                  ref.read(timelineProvider.notifier).toggleReaction(
                        groupId: widget.groupId,
                        postId: post.id,
                        currentReaction: post.hasReacted,
                      );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        post.hasReacted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 14,
                        color: post.hasReacted ? AppTheme.coralColor : Colors.white,
                      ),
                      if (post.reactionCount > 0) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${post.reactionCount}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ],
                  ),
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.borderColor,
          style: BorderStyle.solid,
        ),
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
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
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
