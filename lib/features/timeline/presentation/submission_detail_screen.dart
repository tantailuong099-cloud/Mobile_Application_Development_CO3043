import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/config/api_config.dart';
import '../../../data/models/post_model.dart';
import '../../home/providers/crew_provider.dart';
import '../providers/timeline_provider.dart';

class SubmissionDetailScreen extends ConsumerStatefulWidget {
  final PostModel post;

  const SubmissionDetailScreen({super.key, required this.post});

  @override
  ConsumerState<SubmissionDetailScreen> createState() => _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends ConsumerState<SubmissionDetailScreen> {
  late bool _hasReacted;
  late int _reactionCount;

  @override
  void initState() {
    super.initState();
    _hasReacted = widget.post.hasReacted;
    _reactionCount = widget.post.reactionCount;
  }

  Future<void> _toggleReaction() async {
    final crewState = ref.read(crewProvider);
    final groupId = crewState.selectedCrew?.id ?? '';
    if (groupId.isEmpty) return;

    final prevReacted = _hasReacted;
    final prevCount = _reactionCount;

    setState(() {
      _hasReacted = !prevReacted;
      _reactionCount = _hasReacted ? prevCount + 1 : (prevCount > 0 ? prevCount - 1 : 0);
    });

    final success = await ref.read(timelineProvider.notifier).toggleReaction(
          groupId: groupId,
          postId: widget.post.id,
          currentReaction: prevReacted,
        );

    if (!success && mounted) {
      setState(() {
        _hasReacted = prevReacted;
        _reactionCount = prevCount;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = ApiConfig.resolveImageUrl(widget.post.imagePath);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.post.authorName,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: InteractiveViewer(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.broken_image_rounded, color: Colors.white54, size: 48),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom detail card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: const BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppTheme.surfaceColor,
                            child: Text(
                              widget.post.authorName.isNotEmpty
                                  ? widget.post.authorName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.post.authorName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                widget.post.createdAt.toIso8601String().split('T').first,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Heart reaction button
                      InkWell(
                        onTap: _toggleReaction,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: _hasReacted
                                ? AppTheme.coralColor.withOpacity(0.15)
                                : AppTheme.surfaceColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: _hasReacted ? AppTheme.coralColor : AppTheme.borderColor,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _hasReacted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: _hasReacted ? AppTheme.coralColor : AppTheme.textSecondary,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$_reactionCount',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _hasReacted ? AppTheme.coralColor : AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (widget.post.caption != null && widget.post.caption!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      widget.post.caption!,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
