import 'package:flutter_test/flutter_test.dart';
import 'package:daily_crew/core/config/api_config.dart';
import 'package:daily_crew/data/models/crew_model.dart';
import 'package:daily_crew/data/models/post_model.dart';
import 'package:daily_crew/data/models/challenge_model.dart';

void main() {
  group('Data Models & ApiConfig Unit Tests', () {
    test('ApiConfig.resolveImageUrl correctly handles relative and absolute URLs', () {
      expect(ApiConfig.resolveImageUrl(''), equals(''));

      const fullUrl = 'https://cdn.example.com/photo.jpg';
      expect(ApiConfig.resolveImageUrl(fullUrl), equals(fullUrl));

      const relativeUrl = '/uploads/crew-123/snap.jpg';
      final resolved = ApiConfig.resolveImageUrl(relativeUrl);
      expect(resolved.endsWith(relativeUrl), isTrue);
      expect(resolved.startsWith('http'), isTrue);
    });

    test('CrewModel.fromJson deserializes group payload correctly', () {
      final json = {
        'id': 'crew-uuid-1',
        'name': 'Study Buddies',
        'ownerId': 'user-1',
        'role': 'MEMBER',
        'inviteCode': 'ABC12345',
        'memberCount': 5,
        'membersCount': 5,
        'maxMembers': 50,
      };

      final crew = CrewModel.fromJson(json);
      expect(crew.id, equals('crew-uuid-1'));
      expect(crew.name, equals('Study Buddies'));
      expect(crew.ownerId, equals('user-1'));
      expect(crew.inviteCode, equals('ABC12345'));
      expect(crew.membersCount, equals(5));
      expect(crew.maxMembers, equals(50));
      expect(crew.role, equals('MEMBER'));
      expect(crew.isOwner, isFalse);
    });

    test('PostModel.fromJson parses post and resolves image URL', () {
      final json = {
        'id': 'post-uuid-9',
        'groupId': 'group-1',
        'author': {
          'id': 'user-99',
          'displayName': 'Alex',
        },
        'challengeId': 'ch-1',
        'caption': 'Desk setup for finals!',
        'imageUrl': '/uploads/posts/desk.jpg',
        'reactionCount': 3,
        'hasReacted': true,
        'createdAt': '2026-11-28T12:00:00Z',
      };

      final post = PostModel.fromJson(json);
      expect(post.id, equals('post-uuid-9'));
      expect(post.author.displayName, equals('Alex'));
      expect(post.caption, equals('Desk setup for finals!'));
      expect(post.reactionCount, equals(3));
      expect(post.hasReacted, isTrue);
      expect(post.imageUrl.contains('/uploads/posts/desk.jpg'), isTrue);
      expect(post.imageUrl.startsWith('http'), isTrue);
    });

    test('DailyChallengeModel.fromJson parses challenge data accurately', () {
      final json = {
        'challengeId': 'ch-uuid-88',
        'prompt': 'Show your morning drink',
        'challengeDate': '2026-11-28',
        'displayOrder': 1,
      };

      final challenge = DailyChallengeModel.fromJson(json);
      expect(challenge.id, equals('ch-uuid-88'));
      expect(challenge.prompt, equals('Show your morning drink'));
      expect(challenge.challengeDate, equals('2026-11-28'));
      expect(challenge.isSubmitted, isFalse);
    });
  });
}
