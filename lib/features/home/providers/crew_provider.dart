import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/crew_model.dart';
import '../../../data/repositories/crew_repository.dart';
import '../../auth/providers/auth_provider.dart';

final crewRepositoryProvider = Provider<CrewRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return CrewRepository(dioClient);
});

class CrewState {
  final List<CrewModel> crews;
  final CrewModel? selectedCrew;
  final bool isLoading;
  final String? errorMessage;

  const CrewState({
    this.crews = const [],
    this.selectedCrew,
    this.isLoading = false,
    this.errorMessage,
  });

  CrewState copyWith({
    List<CrewModel>? crews,
    CrewModel? selectedCrew,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CrewState(
      crews: crews ?? this.crews,
      selectedCrew: selectedCrew ?? this.selectedCrew,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CrewNotifier extends StateNotifier<CrewState> {
  final CrewRepository _repository;

  CrewNotifier(this._repository) : super(const CrewState());

  Future<void> loadCrews() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final crews = await _repository.getUserCrews();
      CrewModel? selected = state.selectedCrew;
      if (crews.isNotEmpty) {
        if (selected == null || !crews.any((c) => c.id == selected!.id)) {
          selected = crews.first;
        } else {
          selected = crews.firstWhere((c) => c.id == selected!.id);
        }
      } else {
        selected = null;
      }
      state = state.copyWith(
        crews: crews,
        selectedCrew: selected,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void selectCrew(CrewModel crew) {
    state = state.copyWith(selectedCrew: crew);
  }

  Future<CrewModel?> createCrew({
    required String name,
    required int maxMembers,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final newCrew = await _repository.createCrew(name: name, maxMembers: maxMembers);
      await loadCrews();
      state = state.copyWith(selectedCrew: newCrew, isLoading: false);
      return newCrew;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return null;
    }
  }

  Future<CrewModel?> joinCrew(String inviteCode) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final crew = await _repository.joinCrew(inviteCode);
      await loadCrews();
      state = state.copyWith(selectedCrew: crew, isLoading: false);
      return crew;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return null;
    }
  }

  Future<String?> rotateInviteCode(String groupId) async {
    try {
      final newCode = await _repository.rotateInviteCode(groupId);
      await loadCrews();
      return newCode;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString().replaceFirst('Exception: ', ''));
      return null;
    }
  }

  Future<CrewModel?> loadCrewDetail(String groupId) async {
    try {
      final detail = await _repository.getGroupDetail(groupId);
      state = state.copyWith(selectedCrew: detail);
      return detail;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString().replaceFirst('Exception: ', ''));
      return null;
    }
  }

  Future<bool> updateCrewName(String groupId, String name) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.updateCrewName(groupId, name);
      await loadCrews();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> removeMember(String groupId, String targetUserId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.removeMember(groupId, targetUserId);
      await loadCrewDetail(groupId);
      await loadCrews();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> deleteCrew(String groupId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.deleteCrew(groupId);
      await loadCrews();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }
}

final crewProvider = StateNotifierProvider<CrewNotifier, CrewState>((ref) {
  final repo = ref.watch(crewRepositoryProvider);
  return CrewNotifier(repo);
});
