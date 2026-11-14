import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_crew/core/network/dio_client.dart';
import 'package:daily_crew/data/models/crew_model.dart';

final crewRepositoryProvider = Provider<CrewRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return CrewRepository(dioClient);
});

class CrewRepository {
  final Dio _dio;

  CrewRepository(dynamic dioOrClient)
      : _dio = dioOrClient is DioClient ? dioOrClient.dio : dioOrClient as Dio;

  Future<List<CrewModel>> listGroups() async {
    final response = await _dio.get('/groups');
    final list = response.data as List<dynamic>? ?? [];
    return list
        .map((e) => CrewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CrewModel>> getUserCrews() => listGroups();

  Future<CrewModel> getGroupDetail(String groupId) async {
    final response = await _dio.get('/groups/$groupId');
    return CrewModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> createGroup({
    required String name,
    String? idempotencyKey,
  }) async {
    final response = await _dio.post('/groups', data: {
      'name': name.trim(),
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<CrewModel> createCrew({
    required String name,
    required int maxMembers,
  }) async {
    final res = await createGroup(name: name);
    return CrewModel.fromJson(res);
  }

  Future<CrewModel> joinGroup(String inviteCode) async {
    final response = await _dio.post('/groups/join', data: {
      'inviteCode': inviteCode.trim().toUpperCase(),
    });
    return CrewModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CrewModel> joinCrew(String inviteCode) => joinGroup(inviteCode);

  Future<String> rotateInviteCode(String groupId) async {
    final response = await _dio.post('/groups/$groupId/invite/rotate');
    return (response.data['inviteCode'] ?? '').toString();
  }

  Future<CrewModel> updateCrewName(String groupId, String name) async {
    final response = await _dio.patch('/groups/$groupId', data: {'name': name.trim()});
    return CrewModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> removeMember(String groupId, String targetUserId) async {
    await _dio.delete('/groups/$groupId/members/$targetUserId');
  }

  Future<void> deleteCrew(String groupId) async {
    await _dio.delete('/groups/$groupId');
  }
}
