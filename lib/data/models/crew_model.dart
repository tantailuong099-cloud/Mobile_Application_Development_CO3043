class CrewMember {
  final String userId;
  final String displayName;
  final String role; // 'OWNER' | 'MEMBER'
  final String? email;
  final String? joinedAt;

  CrewMember({
    required this.userId,
    required this.displayName,
    required this.role,
    this.email,
    this.joinedAt,
  });

  bool get isOwner => role == 'OWNER';

  factory CrewMember.fromJson(Map<String, dynamic> json) {
    return CrewMember(
      userId: json['userId']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? 'Member',
      role: json['role']?.toString() ?? 'MEMBER',
      email: json['email']?.toString(),
      joinedAt: json['joinedAt']?.toString(),
    );
  }
}

class CrewModel {
  final String id;
  final String name;
  final String role;
  final int memberCount;
  final int todayChallengeCount;
  final List<CrewMember> members;
  final String? ownerId;
  final int maxMembers;
  final String? inviteCode;

  CrewModel({
    required this.id,
    required this.name,
    required this.role,
    required this.memberCount,
    this.todayChallengeCount = 0,
    this.members = const [],
    this.ownerId,
    this.maxMembers = 50,
    this.inviteCode,
  });

  bool get isOwner => role == 'OWNER';
  int get membersCount => memberCount;

  factory CrewModel.fromJson(Map<String, dynamic> json) {
    var rawMembers = json['members'] as List<dynamic>? ?? [];
    List<CrewMember> parsedMembers = rawMembers
        .map((m) => CrewMember.fromJson(m as Map<String, dynamic>))
        .toList();

    return CrewModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed Crew',
      role: json['role']?.toString() ?? 'MEMBER',
      memberCount: json['memberCount'] is int
          ? json['memberCount'] as int
          : (json['membersCount'] is int
              ? json['membersCount'] as int
              : (parsedMembers.isNotEmpty ? parsedMembers.length : 1)),
      todayChallengeCount: json['todayChallengeCount'] is int
          ? json['todayChallengeCount'] as int
          : 0,
      members: parsedMembers,
      ownerId: json['ownerId']?.toString(),
      maxMembers: json['maxMembers'] is int ? json['maxMembers'] as int : 50,
      inviteCode: json['inviteCode']?.toString(),
    );
  }
}
