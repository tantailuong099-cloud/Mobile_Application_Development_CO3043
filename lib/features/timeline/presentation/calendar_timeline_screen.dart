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
          // View Switcher Bar (Material 3 SegmentedButton with checkmark + label)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(
                    value: 0,
                    label: Text('Feed'),
                    icon: Icon(Icons.photo_library_outlined),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    label: Text('Calendar'),
                    icon: Icon(Icons.calendar_month_outlined),
                  ),
                ],
                selected: {_viewMode},
                onSelectionChanged: (selected) {
                  setState(() => _viewMode = selected.first);
                },
              ),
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
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: 2,
        itemBuilder: (context, _) => _buildFeedSkeleton(),
      );
    }

    if (timelineState.errorMessage != null && timelineState.posts.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const SizedBox(height: 48),
          const Center(
            child: Icon(Icons.cloud_off_rounded, size: 56, color: AppTheme.coralColor),
          ),
          const SizedBox(height: 16),
          const Text(
            'Could Not Load Feed',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            timelineState.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
            onPressed: () => ref.read(timelineProvider.notifier).loadTimeline(groupId, refresh: true),
          ),
        ],
      );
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
                Semantics(
                  button: true,
                  label: '${post.hasReacted ? 'Remove heart' : 'Add heart'}, ${post.reactionCount} reactions',
                  child: InkWell(
                    onTap: () {
                      ref.read(timelineProvider.notifier).toggleReaction(
                            groupId: groupId,
                            postId: post.id,
                            currentReaction: post.hasReacted,
                          );
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                                size: 18,
                                color: post.hasReacted ? AppTheme.coralColor : AppTheme.textSecondary,
                              ),
                              if (post.reactionCount > 0) ...[
                                const SizedBox(width: 5),
                                Text(
                                  '${post.reactionCount}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: post.hasReacted ? AppTheme.coralColor : AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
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
          // Month navigation + direct date picker
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous month',
                icon: const Icon(Icons.chevron_left_rounded, color: AppTheme.textPrimary),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                  });
                  final mStr = '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}';
                  ref.read(challengeProvider.notifier).loadCalendar(groupId, mStr);
                },
              ),
              Semantics(
                button: true,
                label: 'Pick a specific date',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final nowUtc = DateTime.now().toUtc();
                    final initial = _currentMonth.isAfter(nowUtc) ? nowUtc : _currentMonth;
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: initial,
                      firstDate: DateTime(2024, 1, 1),
                      lastDate: nowUtc,
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        _currentMonth = DateTime(picked.year, picked.month);
                      });
                      final mStr = '${picked.year}-${picked.month.toString().padLeft(2, '0')}';
                      ref.read(challengeProvider.notifier).loadCalendar(groupId, mStr);
                      final dateStr = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                      context.push('/timeline/day?groupId=$groupId&date=$dateStr');
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$monthName $year',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.event_rounded, size: 18, color: AppTheme.primaryColor),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next month',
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
              final todayUtcStr = DateTime.now().toUtc().toIso8601String().split('T').first;
              final isFuture = dateStr.compareTo(todayUtcStr) > 0;
              final hasChallenge = !isFuture && activeDates.contains(dateStr);
              final isToday = dateStr == todayUtcStr;

              return Semantics(
                button: !isFuture,
                enabled: !isFuture,
                label: isFuture ? '$dateStr future date unavailable' : 'View challenges for $dateStr',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: isFuture
                      ? null
                      : () {
                          context.push('/timeline/day?groupId=$groupId&date=$dateStr');
                        },
                  child: Opacity(
                    opacity: isFuture ? 0.35 : 1.0,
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
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                                  color: isToday ? AppTheme.primaryColor : AppTheme.textPrimary,
                                ),
                              ),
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
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Dot marks dates with a daily prompt',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeedSkeleton() {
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
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 120,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 80,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 1,
            child: Container(color: AppTheme.surfaceColor),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              height: 16,
              width: 180,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
