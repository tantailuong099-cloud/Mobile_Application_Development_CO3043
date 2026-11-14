import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/post_model.dart';
import '../../../data/repositories/post_repository.dart';
import '../../auth/providers/auth_provider.dart';

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return PostRepository(dioClient);
});

class TimelineState {
  final List<PostModel> posts;
  final bool isLoading;
  final bool isPosting;
  final String? nextCursor;
  final String? errorMessage;

  const TimelineState({
    this.posts = const [],
    this.isLoading = false,
    this.isPosting = false,
    this.nextCursor,
    this.errorMessage,
  });

  TimelineState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? isPosting,
    String? nextCursor,
    String? errorMessage,
  }) {
    return TimelineState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isPosting: isPosting ?? this.isPosting,
      nextCursor: nextCursor ?? this.nextCursor,
      errorMessage: errorMessage,
    );
  }
}

class TimelineNotifier extends StateNotifier<TimelineState> {
  final PostRepository _repository;

  TimelineNotifier(this._repository) : super(const TimelineState());

  Future<void> loadTimeline(String groupId, {bool refresh = true}) async {
    if (refresh) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }
    try {
      final res = await _repository.getTimeline(
        groupId: groupId,
        cursor: refresh ? null : state.nextCursor,
      );
      final newPosts = refresh ? res.items : [...state.posts, ...res.items];
      state = state.copyWith(
        posts: newPosts,
        nextCursor: res.nextCursor,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<bool> toggleReaction({
    required String groupId,
    required String postId,
    required bool currentReaction,
  }) async {
    try {
      final newCount = currentReaction
          ? await _repository.removeReaction(groupId, postId)
          : await _repository.addReaction(groupId, postId);

      final updatedPosts = state.posts.map((p) {
        if (p.id == postId) {
          return p.copyWith(
            hasReacted: !currentReaction,
            reactionCount: newCount,
          );
        }
        return p;
      }).toList();

      state = state.copyWith(posts: updatedPosts);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<PostModel?> submitPost({
    required String groupId,
    required String challengeId,
    File? file,
    Uint8List? bytes,
    String? fileName,
    String? caption,
    bool replace = false,
  }) async {
    state = state.copyWith(isPosting: true, errorMessage: null);
    try {
      // 1 request duy nhất: Gửi ảnh + thông tin bài đăng thẳng lên Backend
      // Backend tự đẩy buffer ảnh lên Cloudflare R2 -> lấy link CDN -> lưu vào DB
      final post = await _repository.submitPostWithFile(
        groupId: groupId,
        challengeId: challengeId,
        file: file,
        bytes: bytes,
        fileName: fileName,
        caption: caption,
        replace: replace,
      );

      await loadTimeline(groupId, refresh: true);
      state = state.copyWith(isPosting: false);
      return post;
    } catch (e) {
      state = state.copyWith(
        isPosting: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return null;
    }
  }
}

final timelineProvider = StateNotifierProvider<TimelineNotifier, TimelineState>((ref) {
  final repo = ref.watch(postRepositoryProvider);
  return TimelineNotifier(repo);
});
