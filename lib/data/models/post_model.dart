import '../../core/config/api_config.dart';

class PostAuthor {
  final String id;
  final String displayName;

  PostAuthor({
    required this.id,
    required this.displayName,
  });

  factory PostAuthor.fromJson(Map<String, dynamic> json) {
    return PostAuthor(
      id: json['id']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? 'Friend',
    );
  }
}

class PostModel {
  final String id;
  final String? groupId;
  final PostAuthor author;
  final String? challengeId;
  final String? challengeDate;
  final String? challengePrompt;
  final String? caption;
  final String imageUrl;
  final int reactionCount;
  final bool hasReacted;
  final DateTime createdAt;

  PostModel({
    required this.id,
    this.groupId,
    required this.author,
    this.challengeId,
    this.challengeDate,
    this.challengePrompt,
    this.caption,
    required this.imageUrl,
    this.reactionCount = 0,
    this.hasReacted = false,
    required this.createdAt,
  });

  bool get isOwner => false;
  String get imagePath => imageUrl;
  String get authorName => author.displayName;
  String get userId => author.id;

  PostModel copyWith({
    int? reactionCount,
    bool? hasReacted,
  }) {
    return PostModel(
      id: id,
      groupId: groupId,
      author: author,
      challengeId: challengeId,
      challengeDate: challengeDate,
      challengePrompt: challengePrompt,
      caption: caption,
      imageUrl: imageUrl,
      reactionCount: reactionCount ?? this.reactionCount,
      hasReacted: hasReacted ?? this.hasReacted,
      createdAt: createdAt,
    );
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id']?.toString() ?? '',
      groupId: json['groupId']?.toString(),
      author: json['author'] != null
          ? PostAuthor.fromJson(json['author'] as Map<String, dynamic>)
          : PostAuthor(id: '', displayName: 'Friend'),
      challengeId: json['challengeId']?.toString(),
      challengeDate: json['challengeDate']?.toString(),
      challengePrompt: json['challengePrompt']?.toString(),
      caption: json['caption']?.toString(),
      imageUrl: ApiConfig.resolveImageUrl(json['imageUrl']?.toString() ?? ''),
      reactionCount:
          json['reactionCount'] is int ? json['reactionCount'] as int : 0,
      hasReacted: json['hasReacted'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
