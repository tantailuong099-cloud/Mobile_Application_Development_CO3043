import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/challenge_model.dart';
import '../../../data/repositories/challenge_repository.dart';
import '../../auth/providers/auth_provider.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ChallengeRepository(dioClient);
});

class ChallengeState {
  final List<DailyChallengeModel> todayChallenges;
  final DailyChallengeModel? selectedChallenge;
  final List<String> activeDates;
  final List<DailyChallengeModel> dateChallenges;
  final bool isLoading;
  final String? errorMessage;

  const ChallengeState({
    this.todayChallenges = const [],
    this.selectedChallenge,
    this.activeDates = const [],
    this.dateChallenges = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  DailyChallengeModel? get activeChallenge =>
      selectedChallenge ?? (todayChallenges.isNotEmpty ? todayChallenges.first : null);

  ChallengeState copyWith({
    List<DailyChallengeModel>? todayChallenges,
    DailyChallengeModel? selectedChallenge,
    List<String>? activeDates,
    List<DailyChallengeModel>? dateChallenges,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ChallengeState(
      todayChallenges: todayChallenges ?? this.todayChallenges,
      selectedChallenge: selectedChallenge ?? this.selectedChallenge,
      activeDates: activeDates ?? this.activeDates,
      dateChallenges: dateChallenges ?? this.dateChallenges,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class ChallengeNotifier extends StateNotifier<ChallengeState> {
  final ChallengeRepository _repository;

  ChallengeNotifier(this._repository) : super(const ChallengeState());

  Future<void> loadTodayChallenges(String groupId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final challenges = await _repository.getTodayChallenges(groupId);
      DailyChallengeModel? selected = state.selectedChallenge;
      if (challenges.isNotEmpty) {
        if (selected == null || !challenges.any((c) => c.id == selected!.id)) {
          selected = challenges.first;
        } else {
          selected = challenges.firstWhere((c) => c.id == selected!.id);
        }
      } else {
        selected = null;
      }
      state = state.copyWith(
        todayChallenges: challenges,
        selectedChallenge: selected,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void selectChallenge(DailyChallengeModel challenge) {
    state = state.copyWith(selectedChallenge: challenge);
  }

  Future<DailyChallengeModel?> createChallenge(
    String groupId,
    String prompt, {
    String? date,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final newChallenge = await _repository.createChallenge(
        groupId,
        prompt,
        date: date,
      );
      final todayStr = DateTime.now().toUtc().toIso8601String().split('T').first;
      final isToday = date == null || date == todayStr;
      final updatedList = isToday ? [newChallenge] : state.todayChallenges;
      state = state.copyWith(
        todayChallenges: updatedList,
        selectedChallenge: isToday ? newChallenge : state.selectedChallenge,
        isLoading: false,
      );
      return newChallenge;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return null;
    }
  }

  Future<void> loadCalendar(String groupId, String month) async {
    try {
      final dates = await _repository.getCalendarActiveDates(groupId, month);
      state = state.copyWith(activeDates: dates);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadChallengesForDate(String groupId, String date) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await _repository.getChallengesForDate(groupId, date);
      state = state.copyWith(dateChallenges: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}

final challengeProvider = StateNotifierProvider<ChallengeNotifier, ChallengeState>((ref) {
  final repo = ref.watch(challengeRepositoryProvider);
  return ChallengeNotifier(repo);
});
