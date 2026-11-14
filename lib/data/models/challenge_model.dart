class ChallengeSubmission {
  final String id;
  final String? caption;
  final String imageUrl;
  final DateTime createdAt;

  ChallengeSubmission({
    required this.id,
    this.caption,
    required this.imageUrl,
    required this.createdAt,
  });

  factory ChallengeSubmission.fromJson(Map<String, dynamic> json) {
    return ChallengeSubmission(
      id: json['id']?.toString() ?? '',
      caption: json['caption']?.toString(),
      imageUrl: json['imageUrl']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class ChallengeModel {
  final String challengeId;
  final int displayOrder;
  final String prompt;
  final ChallengeSubmission? submission;
  final int postCount;
  final String challengeDate;

  ChallengeModel({
    required this.challengeId,
    required this.displayOrder,
    required this.prompt,
    this.submission,
    this.postCount = 0,
    this.challengeDate = '',
  });

  bool get isSubmitted => submission != null;
  String get id => challengeId;
  String get description => prompt;

  factory ChallengeModel.fromJson(Map<String, dynamic> json) {
    return ChallengeModel(
      challengeId: json['challengeId']?.toString() ?? '',
      displayOrder: json['displayOrder'] is int ? json['displayOrder'] as int : 1,
      prompt: json['prompt']?.toString() ??
          json['challengeDescription']?.toString() ??
          'Daily Challenge',
      submission: json['submission'] != null
          ? ChallengeSubmission.fromJson(
              json['submission'] as Map<String, dynamic>)
          : null,
      postCount: json['postCount'] is int ? json['postCount'] as int : 0,
      challengeDate: json['challengeDate']?.toString() ?? json['date']?.toString() ?? '',
    );
  }
}

class CalendarChallengeDate {
  final String date; // YYYY-MM-DD
  final int challengeCount;

  CalendarChallengeDate({
    required this.date,
    required this.challengeCount,
  });

  factory CalendarChallengeDate.fromJson(Map<String, dynamic> json) {
    return CalendarChallengeDate(
      date: json['date']?.toString() ?? '',
      challengeCount:
          json['challengeCount'] is int ? json['challengeCount'] as int : 0,
    );
  }
}

class DailyChallengeModel extends ChallengeModel {
  DailyChallengeModel({
    required super.challengeId,
    required super.displayOrder,
    required super.prompt,
    super.submission,
    super.postCount,
    super.challengeDate,
  });

  factory DailyChallengeModel.fromJson(Map<String, dynamic> json) {
    final c = ChallengeModel.fromJson(json);
    return DailyChallengeModel(
      challengeId: c.challengeId,
      displayOrder: c.displayOrder,
      prompt: c.prompt,
      submission: c.submission,
      postCount: c.postCount,
      challengeDate: c.challengeDate,
    );
  }
}
