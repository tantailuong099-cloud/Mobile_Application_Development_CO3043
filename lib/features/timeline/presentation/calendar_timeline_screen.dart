import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/config/api_config.dart';
import '../../../data/models/post_model.dart';
import '../../challenges/providers/challenge_provider.dart';
import '../../home/providers/crew_provider.dart';
import '../providers/timeline_provider.dart';

class CalendarTimelineScreen extends ConsumerStatefulWidget {
  const CalendarTimelineScreen({super.key});

  @override
  ConsumerState<CalendarTimelineScreen> createState() => _CalendarTimelineScreenState();
}

class _CalendarTimelineScreenState extends ConsumerState<CalendarTimelineScreen> {
  int _viewMode = 0; // 0: Feed, 1: Calendar
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final crew = ref.read(crewProvider).selectedCrew;
    if (crew != null) {
      ref.read(timelineProvider.notifier).loadTimeline(crew.id, refresh: true);
      final monthStr = '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}';
      ref.read(challengeProvider.notifier).loadCalendar(crew.id, monthStr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final crew = ref.watch(crewProvider).selectedCrew;
    final timelineState = ref.watch(timelineProvider);
    final challengeState = ref.watch(challengeProvider);

    if (crew == null) {
      return const Center(
        child: Text(
          'Select a crew to view its timeline',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          // View Switcher Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _viewMode = 0),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _viewMode == 0 ? AppTheme.primaryColor : AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _viewMode == 0 ? AppTheme.primaryColor : AppTheme.borderColor,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Feed',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _viewMode == 0 ? Colors.black : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _viewMode = 1),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _viewMode == 1 ? AppTheme.primaryColor : AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _viewMode == 1 ? AppTheme.primaryColor : AppTheme.borderColor,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Calendar',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _viewMode == 1 ? Colors.black : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _viewMode == 0
                ? _buildFeedView(timelineState, crew.id)
                : _buildCalendarView(challengeState, crew.id),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedView(TimelineState timelineState, String groupId) {
    if (timelineState.isLoading && timelineState.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }

    if (timelineState.posts.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(32),
        children: const [
          SizedBox(height: 60),
          Center(
            child: Icon(Icons.photo_library_outlined, size: 64, color: AppTheme.textSecondary),
          ),
          SizedBox(height: 20),
          Text(
            'No Photos Shared Yet',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
          ),
          SizedBox(height: 8),
          Text(
            'Take a photo for today\'s challenge to appear here!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      );
    }

    return RefreshIndicator(
      color: AppTheme.primaryColor,
      backgroundColor: AppTheme.cardColor,
      onRefresh: () async => ref.read(timelineProvider.notifier).loadTimeline(groupId, refresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: timelineState.posts.length,
        itemBuilder: (context, index) {
          final post = timelineState.posts[index];
          return _buildFeedItem(post, groupId);
        },
      ),
    );
  }

  Widget _buildFeedItem(PostModel post, String groupId) {
    final imageUrl = ApiConfig.resolveImageUrl(post.imagePath);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Author header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.surfaceColor,
                  child: Text(
                    post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : 'U',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryColor, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary, fontSize: 14),
                      ),
                      Text(
                        post.createdAt.toIso8601String().split('T').first,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Photo
          GestureDetector(
            onTap: () => context.push('/submission/${post.id}', extra: post),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppTheme.surfaceColor,
                  child: const Center(
                    child: Icon(Icons.broken_image_rounded, color: AppTheme.textSecondary, size: 40),
                  ),
                ),
              ),
            ),
          ),

          // Caption and heart reaction
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: post.caption != null && post.caption!.isNotEmpty
                      ? Text(
                          post.caption!,
                          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                        )
                      : const Text(
                          'No caption',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontStyle: FontStyle.italic),
                        ),
                ),
                InkWell(
                  onTap: () {
                    ref.read(timelineProvider.notifier).toggleReaction(
                          groupId: groupId,
                          postId: post.id,
                          currentReaction: post.hasReacted,
                        );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: post.hasReacted ? AppTheme.coralColor.withOpacity(0.15) : AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: post.hasReacted ? AppTheme.coralColor : AppTheme.borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          post.hasReacted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 16,
                          color: post.hasReacted ? AppTheme.coralColor : AppTheme.textSecondary,
                        ),
                        if (post.reactionCount > 0) ...[
                          const SizedBox(width: 4),
                          Text(
                            '${post.reactionCount}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: post.hasReacted ? AppTheme.coralColor : AppTheme.textPrimary,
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
        ],
      ),
    );
  }

  Widget _buildCalendarView(ChallengeState challengeState, String groupId) {
    final year = _currentMonth.year;
    final month = _currentMonth.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday; // 1 = Monday, 7 = Sunday

    final monthName = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ][month - 1];

    final activeDates = challengeState.activeDates;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, color: AppTheme.textPrimary),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                  });
                  final mStr = '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}';
                  ref.read(challengeProvider.notifier).loadCalendar(groupId, mStr);
                },
              ),
              Text(
                '$monthName $year',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, color: AppTheme.textPrimary),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                  });
                  final mStr = '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}';
                  ref.read(challengeProvider.notifier).loadCalendar(groupId, mStr);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Day of week labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d) {
              return SizedBox(
                width: 36,
                child: Center(
                  child: Text(
                    d,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Calendar Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42, // 6 rows * 7 days
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - (firstWeekday - 1) + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }

              final dateStr = '$year-${month.toString().padLeft(2, '0')}-${dayNumber.toString().padLeft(2, '0')}';
              final hasChallenge = activeDates.contains(dateStr);
              final isToday = dateStr == DateTime.now().toIso8601String().split('T').first;

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  context.push('/timeline/day?groupId=$groupId&date=$dateStr');
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isToday ? AppTheme.primaryColor.withOpacity(0.15) : AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isToday ? AppTheme.primaryColor : AppTheme.borderColor,
                      width: isToday ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isToday ? AppTheme.primaryColor : AppTheme.textPrimary,
                        ),
                      ),
                      if (hasChallenge) ...[
                        const SizedBox(height: 3),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
