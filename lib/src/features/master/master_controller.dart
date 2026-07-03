import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/app_models.dart';
import '../../core/providers.dart';

class MasterState {
  const MasterState({
    this.isLoadingAppointments = false,
    this.isLoadingServiceCategories = false,
    this.isLoadingServices = false,
    this.isLoadingSchedule = false,
    this.isLoadingPortfolio = false,
    this.isUploadingPortfolio = false,
    this.appointments = const [],
    this.serviceCategories = const [],
    this.services = const [],
    this.schedule = const [],
    this.portfolio = const [],
    this.clientNamesById = const {},
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoadingAppointments;
  final bool isLoadingServiceCategories;
  final bool isLoadingServices;
  final bool isLoadingSchedule;
  final bool isLoadingPortfolio;
  final bool isUploadingPortfolio;
  final List<MasterAppointmentDto> appointments;
  final List<ServiceCategoryDto> serviceCategories;
  final List<MasterServiceDto> services;
  final List<MasterScheduleIntervalDto> schedule;
  final List<PortfolioImageDto> portfolio;
  final Map<int, String> clientNamesById;
  final String? errorMessage;
  final String? infoMessage;

  MasterState copyWith({
    bool? isLoadingAppointments,
    bool? isLoadingServiceCategories,
    bool? isLoadingServices,
    bool? isLoadingSchedule,
    bool? isLoadingPortfolio,
    bool? isUploadingPortfolio,
    List<MasterAppointmentDto>? appointments,
    List<ServiceCategoryDto>? serviceCategories,
    List<MasterServiceDto>? services,
    List<MasterScheduleIntervalDto>? schedule,
    List<PortfolioImageDto>? portfolio,
    Map<int, String>? clientNamesById,
    String? errorMessage,
    String? infoMessage,
    bool clearMessages = false,
  }) {
    return MasterState(
      isLoadingAppointments:
          isLoadingAppointments ?? this.isLoadingAppointments,
      isLoadingServiceCategories:
          isLoadingServiceCategories ?? this.isLoadingServiceCategories,
      isLoadingServices: isLoadingServices ?? this.isLoadingServices,
      isLoadingSchedule: isLoadingSchedule ?? this.isLoadingSchedule,
      isLoadingPortfolio: isLoadingPortfolio ?? this.isLoadingPortfolio,
      isUploadingPortfolio: isUploadingPortfolio ?? this.isUploadingPortfolio,
      appointments: appointments ?? this.appointments,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      services: services ?? this.services,
      schedule: schedule ?? this.schedule,
      portfolio: portfolio ?? this.portfolio,
      clientNamesById: clientNamesById ?? this.clientNamesById,
      errorMessage: clearMessages ? null : errorMessage ?? this.errorMessage,
      infoMessage: clearMessages ? null : infoMessage ?? this.infoMessage,
    );
  }
}

class MasterController extends StateNotifier<MasterState> {
  MasterController(this._ref) : super(const MasterState());

  final Ref _ref;

  Future<void> refreshAll() async {
    await Future.wait([
      loadAppointments(),
      loadServiceCategories(),
      loadServices(),
      loadSchedule(),
      loadPortfolio(),
    ]);
  }

  Future<void> loadAppointments() async {
    state = state.copyWith(isLoadingAppointments: true, clearMessages: true);
    try {
      final appointments =
          await _ref.read(masterRepositoryProvider).loadAppointments();
      final names = Map<int, String>.from(state.clientNamesById);
      final repository = _ref.read(masterRepositoryProvider);
      final missingUserIds = appointments
          .map((appointment) => appointment.userId)
          .toSet()
          .where((id) => !names.containsKey(id))
          .toList();

      for (final id in missingUserIds) {
        names[id] = 'Клиент #$id';
      }

      final loadedUsers = await Future.wait(
        missingUserIds.map((id) async {
          try {
            final user = await repository.loadUserById(id);
            return MapEntry(id, user.fullName);
          } catch (_) {
            return null;
          }
        }),
      );

      for (final entry in loadedUsers) {
        if (entry != null) {
          names[entry.key] = entry.value;
        }
      }

      state = state.copyWith(
          isLoadingAppointments: false,
          appointments: appointments,
          clientNamesById: names);
    } catch (error) {
      state = state.copyWith(
          isLoadingAppointments: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> updateAppointmentStatus(int id, AppointmentStatus status) async {
    try {
      await _ref
          .read(masterRepositoryProvider)
          .updateAppointmentStatus(id, status);
      state = state.copyWith(infoMessage: 'Статус обновлен');
      await loadAppointments();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadServiceCategories() async {
    state =
        state.copyWith(isLoadingServiceCategories: true, clearMessages: true);
    try {
      final categories =
          await _ref.read(masterRepositoryProvider).loadServiceCategories();
      state = state.copyWith(
          isLoadingServiceCategories: false, serviceCategories: categories);
    } catch (error) {
      state = state.copyWith(
          isLoadingServiceCategories: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadServices() async {
    state = state.copyWith(isLoadingServices: true, clearMessages: true);
    try {
      final services = await _ref.read(masterRepositoryProvider).loadServices();
      state = state.copyWith(isLoadingServices: false, services: services);
    } catch (error) {
      state = state.copyWith(
          isLoadingServices: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> createService({
    required String categoryId,
    required String name,
    required String description,
    required String price,
    required String durationMinutes,
  }) async {
    final parsedCategoryId = int.tryParse(categoryId);
    final parsedPrice = double.tryParse(price);
    final parsedDuration = int.tryParse(durationMinutes);
    if (parsedCategoryId == null ||
        name.trim().isEmpty ||
        parsedPrice == null ||
        parsedDuration == null) {
      state = state.copyWith(errorMessage: 'Проверьте поля услуги');
      return;
    }
    try {
      await _ref.read(masterRepositoryProvider).createService(
            categoryId: parsedCategoryId,
            name: name.trim(),
            description: description.trim(),
            price: parsedPrice,
            durationMinutes: parsedDuration,
          );
      state = state.copyWith(infoMessage: 'Услуга добавлена');
      await loadServices();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> deleteService(int id) async {
    try {
      await _ref.read(masterRepositoryProvider).deleteService(id);
      state = state.copyWith(infoMessage: 'Услуга удалена');
      await loadServices();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadSchedule() async {
    state = state.copyWith(isLoadingSchedule: true, clearMessages: true);
    try {
      final schedule = await _ref.read(masterRepositoryProvider).loadSchedule();
      developer.log(
        'loadSchedule received ${schedule.length} intervals',
        name: 'MasterController',
      );
      state = state.copyWith(isLoadingSchedule: false, schedule: schedule);
      developer.log(
        'state.schedule updated to ${state.schedule.length}',
        name: 'MasterController',
      );
    } catch (error) {
      developer.log(
        'loadSchedule failed: $error',
        name: 'MasterController',
      );
      state = state.copyWith(
          isLoadingSchedule: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> createScheduleInterval({
    required int masterId,
    required String workDate,
    required String startTime,
    required String endTime,
  }) async {
    if (workDate.trim().isEmpty ||
        startTime.trim().isEmpty ||
        endTime.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Проверьте поля расписания');
      return;
    }
    try {
      developer.log(
        'createScheduleInterval called with masterId=$masterId',
        name: 'MasterController',
      );
      await _ref.read(masterRepositoryProvider).createScheduleInterval(
            masterId: masterId,
            workDate: workDate.trim(),
            startTime: startTime.trim(),
            endTime: endTime.trim(),
          );
      state = state.copyWith(infoMessage: 'Интервал добавлен');
      await loadSchedule();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> deleteScheduleInterval(int id) async {
    try {
      await _ref.read(masterRepositoryProvider).deleteScheduleInterval(id);
      state = state.copyWith(infoMessage: 'Интервал удален');
      await loadSchedule();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadPortfolio() async {
    state = state.copyWith(isLoadingPortfolio: true, clearMessages: true);
    try {
      final portfolio =
          await _ref.read(masterRepositoryProvider).loadPortfolio();
      portfolio.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = state.copyWith(isLoadingPortfolio: false, portfolio: portfolio);
    } catch (error) {
      state = state.copyWith(
          isLoadingPortfolio: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> uploadPortfolioImage(XFile file) async {
    state = state.copyWith(isUploadingPortfolio: true, clearMessages: true);
    try {
      await _ref.read(masterRepositoryProvider).uploadPortfolioImage(file);
      state = state.copyWith(
          isUploadingPortfolio: false, infoMessage: 'Фото добавлено');
      await loadPortfolio();
    } catch (error) {
      state = state.copyWith(
          isUploadingPortfolio: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> deletePortfolioImage(int id) async {
    try {
      await _ref.read(masterRepositoryProvider).deletePortfolioImage(id);
      state = state.copyWith(infoMessage: 'Фото удалено');
      await loadPortfolio();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  void clearMessage() => state = state.copyWith(clearMessages: true);
}

final masterControllerProvider =
    StateNotifierProvider<MasterController, MasterState>((ref) {
  return MasterController(ref);
});
