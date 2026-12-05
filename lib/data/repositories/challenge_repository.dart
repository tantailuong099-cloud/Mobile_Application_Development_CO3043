import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../models/challenge_model.dart';

class ChallengeRepository {
  final DioClient _dioClient;

  ChallengeRepository(this._dioClient);

  Dio get _dio => _dioClient.dio;

  Future<List<DailyChallengeModel>> getTodayChallenges(String groupId) async {
    final response = await _dio.get('/groups/$groupId/challenges/today');
    final raw = response.data;
    final List list = raw is Map ? (raw['items'] as List? ?? []) : (raw as List? ?? []);
    return list.map((json) => DailyChallengeModel.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<DailyChallengeModel> createChallenge(
    String groupId,
    String prompt, {
    String? date,
  }) async {
    final response = await _dio.post(
      '/groups/$groupId/challenges',
      data: {
        'prompt': prompt.trim(),
        if (date != null && date.isNotEmpty) 'date': date,
      },
    );
    return DailyChallengeModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<String>> getCalendarActiveDates(String groupId, String month) async {
    final response = await _dio.get(
      '/groups/$groupId/challenges/calendar',
      queryParameters: {'month': month},
    );
    final raw = response.data;
    if (raw is List) {
      return raw
          .map((e) => e is Map ? (e['date'] ?? '').toString() : e.toString())
          .where((d) => d.isNotEmpty)
          .toList();
    }
    if (raw is Map<String, dynamic>) {
      final dates = raw['activeDates'] as List? ?? [];
      return dates.map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<List<DailyChallengeModel>> getChallengesForDate(String groupId, String date) async {
    final response = await _dio.get(
      '/groups/$groupId/challenges',
      queryParameters: {'date': date},
    );
    final data = response.data as List;
    return data.map((json) => DailyChallengeModel.fromJson(json as Map<String, dynamic>)).toList();
  }
}
