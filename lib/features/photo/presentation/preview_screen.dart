import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../timeline/providers/timeline_provider.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  final Uint8List bytes;
  final String fileName;
  final File? file;
  final String groupId;
  final String challengeId;
  final bool isReplaceInitial;

  const PreviewScreen({
    super.key,
    required this.bytes,
    this.fileName = 'photo.jpg',
    this.file,
    required this.groupId,
    required this.challengeId,
    this.isReplaceInitial = false,
  });

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  final _captionController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _submit({bool replace = false}) async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final caption = _captionController.text.trim();
    final post = await ref.read(timelineProvider.notifier).submitPost(
          groupId: widget.groupId,
          challengeId: widget.challengeId,
          bytes: widget.bytes,
          fileName: widget.fileName,
          file: widget.file,
          caption: caption.isEmpty ? null : caption,
          replace: replace || widget.isReplaceInitial,
        );

    setState(() => _isSubmitting = false);

    if (post != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo shared with your crew!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      context.go('/crews/${widget.groupId}');
    } else {
      final err = ref.read(timelineProvider).errorMessage;
      if (err != null && (err.contains('already posted') || err.contains('409'))) {
        _showReplaceConfirmDialog();
      } else {
        setState(() => _errorMessage = err ?? 'Failed to submit post');
      }
    }
  }

  void _showReplaceConfirmDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Replace Today\'s Photo?', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: const Text(
          'You already have a photo submitted for today in this crew. Would you like to overwrite it with this new photo?',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _submit(replace: true);
            },
            child: const Text('Replace'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          widget.isReplaceInitial ? 'Retake Photo' : 'Daily Snap Preview',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo Container with responsive AspectRatio
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: AspectRatio(
                    aspectRatio: 0.78,
                    child: widget.bytes.isNotEmpty
                        ? Image.memory(
                            widget.bytes,
                            fit: BoxFit.cover,
                          )
                        : (widget.file != null
                            ? Image.file(
                                widget.file!,
                                fit: BoxFit.cover,
                              )
                            : const Center(child: Icon(Icons.broken_image_rounded, size: 48))),
                  ),
                ),
              ),
              // Image size & normalization guidance (Report Table 13 S08)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Normalized JPEG (${(widget.bytes.length / 1024).toStringAsFixed(0)} KB • max 300 KB, 1280 px)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ),
              const SizedBox(height: 14),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.coralColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.coralColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppTheme.coralColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppTheme.coralColor, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Caption input field
              TextField(
                controller: _captionController,
                maxLength: 120,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
                decoration: const InputDecoration(
                  labelText: 'Caption (optional)',
                  hintText: 'Add a thought or caption...',
                  helperText: 'Up to 120 characters',
                  prefixIcon: Icon(Icons.edit_note_rounded, color: AppTheme.textSecondary),
                  counterStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ),
              const SizedBox(height: 20),

              // Primary Action Button (indeterminate progress, no fabricated % per Report 6.9)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isSubmitting ? null : () => _submit(replace: widget.isReplaceInitial),
                icon: _isSubmitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.buttonDarkText,
                        ),
                      )
                    : Icon(_errorMessage != null ? Icons.refresh_rounded : Icons.send_rounded, size: 20),
                label: Text(
                  _isSubmitting
                      ? 'Uploading photo...'
                      : (_errorMessage != null
                          ? 'Retry Upload'
                          : (widget.isReplaceInitial ? 'Replace Snap' : 'Share with Circle')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
