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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Replace Existing Photo?', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'You already have a photo submitted for today\'s challenge in this crew. Would you like to overwrite it with this new photo?',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
            onPressed: () {
              Navigator.pop(ctx);
              _submit(replace: true);
            },
            child: const Text('Replace', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text('Preview & Caption', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo Container
              Container(
                height: 380,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                clipBehavior: Clip.antiAlias,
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
                        : const Center(child: Icon(Icons.broken_image_rounded))),
              ),
              const SizedBox(height: 20),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.coralColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppTheme.coralColor, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Caption input
              TextField(
                controller: _captionController,
                maxLength: 100,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Add a fun caption... (optional)',
                  hintStyle: const TextStyle(color: AppTheme.textSecondary),
                  filled: true,
                  fillColor: AppTheme.cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppTheme.borderColor),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isSubmitting ? null : () => _submit(replace: widget.isReplaceInitial),
                icon: _isSubmitting
                    ? const SizedBox.shrink()
                    : const Icon(Icons.send_rounded),
                label: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : Text(widget.isReplaceInitial ? 'Replace Photo' : 'Share with Crew'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
