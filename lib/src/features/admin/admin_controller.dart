import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_models.dart';
import '../../core/providers.dart';

class AdminState {
  const AdminState({
    this.isLoading = false,
    this.isCreatingCategory = false,
    this.isLoadingMasterSchedule = false,
    this.selectedMasterId,
    this.masterSchedule = const [],
    this.users = const [],
    this.errorMessage,
    this.infoMessage,
    this.updatingUserId,
  });

  final bool isLoading;
  final bool isCreatingCategory;
  final bool isLoadingMasterSchedule;
  final int? selectedMasterId;
  final List<MasterScheduleIntervalDto> masterSchedule;
  final List<UserAdminDto> users;
  final String? errorMessage;
  final String? infoMessage;
  final int? updatingUserId;

  AdminState copyWith({
    bool? isLoading,
    bool? isCreatingCategory,
    bool? isLoadingMasterSchedule,
    int? selectedMasterId,
    bool clearSelectedMasterId = false,
    List<MasterScheduleIntervalDto>? masterSchedule,
    List<UserAdminDto>? users,
    String? errorMessage,
    String? infoMessage,
    bool clearMessages = false,
    int? updatingUserId,
    bool clearUpdatingUserId = false,
  }) {
    return AdminState(
      isLoading: isLoading ?? this.isLoading,
      isCreatingCategory: isCreatingCategory ?? this.isCreatingCategory,
      isLoadingMasterSchedule: isLoadingMasterSchedule ?? this.isLoadingMasterSchedule,
      selectedMasterId: clearSelectedMasterId ? null : selectedMasterId ?? this.selectedMasterId,
      masterSchedule: masterSchedule ?? this.masterSchedule,
      users: users ?? this.users,
      errorMessage: clearMessages ? null : errorMessage ?? this.errorMessage,
      infoMessage: clearMessages ? null : infoMessage ?? this.infoMessage,
      updatingUserId: clearUpdatingUserId ? null : updatingUserId ?? this.updatingUserId,
    );
  }
}

class AdminController extends StateNotifier<AdminState> {
  AdminController(this._ref) : super(const AdminState());

  final Ref _ref;

  Future<void> loadUsers() async {
    state = state.copyWith(isLoading: true, clearMessages: true, clearUpdatingUserId: true);
    try {
      final users = await _ref.read(adminRepositoryProvider).loadUsers();
      state = state.copyWith(isLoading: false, users: users, infoMessage: users.isEmpty ? 'Пользователи не найдены' : null);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> changeRole(int userId, UserRole currentRole) async {
    final nextRole = currentRole == UserRole.client ? UserRole.master : UserRole.client;
    state = state.copyWith(updatingUserId: userId, clearMessages: true);
    try {
      await _ref.read(adminRepositoryProvider).updateUserRole(userId, nextRole);
      await loadUsers();
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString().replaceFirst('Exception: ', ''), clearUpdatingUserId: true);
    }
  }

  Future<void> createServiceCategory(String name, String description) async {
    if (name.trim().isEmpty || description.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Введите название и описание категории');
      return;
    }
    state = state.copyWith(isCreatingCategory: true, clearMessages: true);
    try {
      await _ref.read(adminRepositoryProvider).createServiceCategory(name: name.trim(), description: description.trim());
      state = state.copyWith(isCreatingCategory: false, infoMessage: 'Категория создана');
    } catch (error) {
      state = state.copyWith(isCreatingCategory: false, errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadMasterSchedule(int masterId) async {
    state = state.copyWith(
      isLoadingMasterSchedule: true,
      selectedMasterId: masterId,
      masterSchedule: const [],
      clearMessages: true,
    );
    try {
      final schedule = await _ref.read(adminRepositoryProvider).loadMasterSchedule(masterId);
      state = state.copyWith(
        isLoadingMasterSchedule: false,
        masterSchedule: schedule,
        infoMessage: schedule.isEmpty ? 'Расписание мастера пустое' : null,
      );
    } catch (error) {
      state = state.copyWith(isLoadingMasterSchedule: false, errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  void clearMessage() => state = state.copyWith(clearMessages: true);
}

final adminControllerProvider = StateNotifierProvider<AdminController, AdminState>((ref) {
  return AdminController(ref);
});
