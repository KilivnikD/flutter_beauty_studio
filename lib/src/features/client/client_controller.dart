import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_models.dart';
import '../../core/providers.dart';
import '../../core/utils/jwt_utils.dart';
import '../auth/auth_controller.dart';

class ClientState {
  const ClientState({
    this.isLoadingServices = false,
    this.isLoadingMasters = false,
    this.isLoadingMasterPortfolio = false,
    this.isLoadingMasterServices = false,
    this.isLoadingSlots = false,
    this.isLoadingAppointments = false,
    this.isCreatingAppointment = false,
    this.selectedServiceCategoryId,
    this.selectedMasterId,
    this.selectedMasterServiceId,
    this.selectedDate = '',
    this.selectedSlotStart,
    this.serviceCategories = const [],
    this.masters = const [],
    this.masterServices = const [],
    this.selectedMasterPortfolio = const [],
    this.availableSlots = const [],
    this.myAppointments = const [],
    this.masterNamesById = const {},
    this.serviceNamesById = const {},
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoadingServices;
  final bool isLoadingMasters;
  final bool isLoadingMasterPortfolio;
  final bool isLoadingMasterServices;
  final bool isLoadingSlots;
  final bool isLoadingAppointments;
  final bool isCreatingAppointment;
  final int? selectedServiceCategoryId;
  final int? selectedMasterId;
  final int? selectedMasterServiceId;
  final String selectedDate;
  final String? selectedSlotStart;
  final List<ServiceCategoryDto> serviceCategories;
  final List<ClientMasterDto> masters;
  final List<ClientMasterServiceDto> masterServices;
  final List<PortfolioImageDto> selectedMasterPortfolio;
  final List<AvailableSlotDto> availableSlots;
  final List<AppointmentDto> myAppointments;
  final Map<int, String> masterNamesById;
  final Map<int, String> serviceNamesById;
  final String? errorMessage;
  final String? infoMessage;

  ClientState copyWith({
    bool? isLoadingServices,
    bool? isLoadingMasters,
    bool? isLoadingMasterPortfolio,
    bool? isLoadingMasterServices,
    bool? isLoadingSlots,
    bool? isLoadingAppointments,
    bool? isCreatingAppointment,
    int? selectedServiceCategoryId,
    bool clearSelectedServiceCategoryId = false,
    int? selectedMasterId,
    bool clearSelectedMasterId = false,
    int? selectedMasterServiceId,
    bool clearSelectedMasterServiceId = false,
    String? selectedDate,
    String? selectedSlotStart,
    bool clearSelectedSlotStart = false,
    List<ServiceCategoryDto>? serviceCategories,
    List<ClientMasterDto>? masters,
    List<ClientMasterServiceDto>? masterServices,
    List<PortfolioImageDto>? selectedMasterPortfolio,
    List<AvailableSlotDto>? availableSlots,
    List<AppointmentDto>? myAppointments,
    Map<int, String>? masterNamesById,
    Map<int, String>? serviceNamesById,
    String? errorMessage,
    String? infoMessage,
    bool clearMessages = false,
  }) {
    return ClientState(
      isLoadingServices: isLoadingServices ?? this.isLoadingServices,
      isLoadingMasters: isLoadingMasters ?? this.isLoadingMasters,
      isLoadingMasterPortfolio:
          isLoadingMasterPortfolio ?? this.isLoadingMasterPortfolio,
      isLoadingMasterServices:
          isLoadingMasterServices ?? this.isLoadingMasterServices,
      isLoadingSlots: isLoadingSlots ?? this.isLoadingSlots,
      isLoadingAppointments:
          isLoadingAppointments ?? this.isLoadingAppointments,
      isCreatingAppointment:
          isCreatingAppointment ?? this.isCreatingAppointment,
      selectedServiceCategoryId: clearSelectedServiceCategoryId
          ? null
          : selectedServiceCategoryId ?? this.selectedServiceCategoryId,
      selectedMasterId: clearSelectedMasterId
          ? null
          : selectedMasterId ?? this.selectedMasterId,
      selectedMasterServiceId: clearSelectedMasterServiceId
          ? null
          : selectedMasterServiceId ?? this.selectedMasterServiceId,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlotStart: clearSelectedSlotStart
          ? null
          : selectedSlotStart ?? this.selectedSlotStart,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      masters: masters ?? this.masters,
      masterServices: masterServices ?? this.masterServices,
      selectedMasterPortfolio:
          selectedMasterPortfolio ?? this.selectedMasterPortfolio,
      availableSlots: availableSlots ?? this.availableSlots,
      myAppointments: myAppointments ?? this.myAppointments,
      masterNamesById: masterNamesById ?? this.masterNamesById,
      serviceNamesById: serviceNamesById ?? this.serviceNamesById,
      errorMessage: clearMessages ? null : errorMessage ?? this.errorMessage,
      infoMessage: clearMessages ? null : infoMessage ?? this.infoMessage,
    );
  }
}

class ClientController extends StateNotifier<ClientState> {
  ClientController(this._ref) : super(const ClientState());

  final Ref _ref;

  Future<void> refreshAll() async {
    await Future.wait(
        [loadServiceCategories(), loadMasters(), loadMyAppointments()]);
  }

  Future<void> loadServiceCategories() async {
    state = state.copyWith(isLoadingServices: true, clearMessages: true);
    try {
      final categories =
          await _ref.read(clientRepositoryProvider).loadServiceCategories();
      state = state.copyWith(
          isLoadingServices: false, serviceCategories: categories);
    } catch (error) {
      state = state.copyWith(
          isLoadingServices: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadMasters([int? categoryId]) async {
    state = state.copyWith(isLoadingMasters: true, clearMessages: true);
    try {
      final repository = _ref.read(clientRepositoryProvider);
      final masters = await repository.loadMasters();
      if (categoryId == null) {
        state = state.copyWith(isLoadingMasters: false, masters: masters);
        return;
      }

      final serviceAvailability = await Future.wait(
        masters.map((master) async {
          try {
            final services = await repository.loadMasterServices(
              master.id,
              categoryId: categoryId,
            );
            return MapEntry(master.id, services.isNotEmpty);
          } catch (_) {
            return MapEntry(master.id, false);
          }
        }),
      );

      final availableMasterIds = serviceAvailability
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toSet();
      final filtered = masters
          .where((master) => availableMasterIds.contains(master.id))
          .toList();

      state = state.copyWith(isLoadingMasters: false, masters: filtered);
    } catch (error) {
      state = state.copyWith(
          isLoadingMasters: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> selectServiceCategory(int id) async {
    state = state.copyWith(
      selectedServiceCategoryId: id,
      clearSelectedMasterId: true,
      clearSelectedMasterServiceId: true,
      clearSelectedSlotStart: true,
      availableSlots: const [],
      masterServices: const [],
      selectedMasterPortfolio: const [],
    );
    await loadMasters(id);
  }

  Future<void> selectMaster(int id) async {
    state = state.copyWith(
      selectedMasterId: id,
      clearSelectedMasterServiceId: true,
      clearSelectedSlotStart: true,
      availableSlots: const [],
      selectedMasterPortfolio: const [],
      masterServices: const [],
    );
    await Future.wait([loadMasterPortfolio(id), loadMasterServices(id)]);
  }

  Future<void> loadMasterServices(int masterId) async {
    state = state.copyWith(isLoadingMasterServices: true, clearMessages: true);
    try {
      final services =
          await _ref.read(clientRepositoryProvider).loadMasterServices(
                masterId,
                categoryId: state.selectedServiceCategoryId,
              );
      state = state.copyWith(
          isLoadingMasterServices: false, masterServices: services);
    } catch (error) {
      state = state.copyWith(
          isLoadingMasterServices: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadMasterPortfolio(int masterId) async {
    state = state.copyWith(isLoadingMasterPortfolio: true, clearMessages: true);
    try {
      final portfolio = await _ref
          .read(clientRepositoryProvider)
          .loadMasterPortfolio(masterId);
      portfolio.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = state.copyWith(
          isLoadingMasterPortfolio: false, selectedMasterPortfolio: portfolio);
    } catch (error) {
      state = state.copyWith(
          isLoadingMasterPortfolio: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  void selectMasterService(int id) => state = state.copyWith(
        selectedMasterServiceId: id,
        clearSelectedSlotStart: true,
        availableSlots: const [],
      );
  void updateDate(String value) => state = state.copyWith(selectedDate: value);
  void selectSlot(String value) =>
      state = state.copyWith(selectedSlotStart: value);

  Future<void> loadAvailableSlots() async {
    final masterId = state.selectedMasterId;
    final serviceId = state.selectedMasterServiceId;
    ClientMasterServiceDto? selectedService;
    for (final service in state.masterServices) {
      if (service.id == serviceId) {
        selectedService = service;
        break;
      }
    }
    final slotMinutes = selectedService?.durationMinutes;
    if (masterId == null ||
        serviceId == null ||
        state.selectedDate.trim().isEmpty ||
        slotMinutes == null ||
        slotMinutes <= 0) {
      state = state.copyWith(errorMessage: 'Выберите мастера, услугу и дату');
      return;
    }
    state = state.copyWith(isLoadingSlots: true, clearMessages: true);
    try {
      final slots =
          await _ref.read(clientRepositoryProvider).loadAvailableSlots(
                masterId: masterId,
                date: state.selectedDate.trim(),
                slotMinutes: slotMinutes,
              );
      state = state.copyWith(
          isLoadingSlots: false,
          availableSlots: slots,
          clearSelectedSlotStart: true);
    } catch (error) {
      state = state.copyWith(
          isLoadingSlots: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> createAppointment() async {
    final masterId = state.selectedMasterId;
    final serviceId = state.selectedMasterServiceId;
    final start = state.selectedSlotStart;
    if (masterId == null ||
        serviceId == null ||
        start == null ||
        start.isEmpty) {
      state = state.copyWith(errorMessage: 'Выберите услугу, мастера и слот');
      return;
    }
    state = state.copyWith(isCreatingAppointment: true, clearMessages: true);
    try {
      await _ref.read(clientRepositoryProvider).createAppointment(
            masterId: masterId,
            masterServiceId: serviceId,
            startDatetime: start,
          );
      state = state.copyWith(
          isCreatingAppointment: false, infoMessage: 'Запись успешно создана');
      await Future.wait([loadMyAppointments(), loadAvailableSlots()]);
    } catch (error) {
      state = state.copyWith(
          isCreatingAppointment: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadMyAppointments() async {
    state = state.copyWith(isLoadingAppointments: true, clearMessages: true);
    try {
      final appointments =
          await _ref.read(clientRepositoryProvider).loadAppointments();
      developer.log(
        'loadMyAppointments received ${appointments.length} appointments',
        name: 'ClientController',
      );
      final masterNames = Map<int, String>.from(state.masterNamesById);
      final serviceNames = Map<int, String>.from(state.serviceNamesById);
      final repository = _ref.read(clientRepositoryProvider);
      final uniqueMasterIds =
          appointments.map((appointment) => appointment.masterId).toSet().toList();

      for (final masterId in uniqueMasterIds) {
        masterNames.putIfAbsent(masterId, () => 'Мастер #$masterId');
      }

      final masterResults = await Future.wait(
        uniqueMasterIds.map((masterId) async {
          try {
            final master = await repository.loadMasterById(masterId);
            return MapEntry(masterId, master.fullName);
          } catch (_) {
            return null;
          }
        }),
      );

      for (final entry in masterResults) {
        if (entry != null) {
          masterNames[entry.key] = entry.value;
        }
      }

      final servicesByMaster = await Future.wait(
        uniqueMasterIds.map((masterId) async {
          try {
            final services = await repository.loadMasterServices(masterId);
            return services;
          } catch (_) {
            return const <ClientMasterServiceDto>[];
          }
        }),
      );

      for (final services in servicesByMaster) {
        for (final service in services) {
          serviceNames[service.id] = service.name;
        }
      }

      state = state.copyWith(
        isLoadingAppointments: false,
        myAppointments: appointments,
        masterNamesById: masterNames,
        serviceNamesById: serviceNames,
      );
      developer.log(
        'state.myAppointments updated to ${state.myAppointments.length}',
        name: 'ClientController',
      );
    } catch (error) {
      developer.log(
        'loadMyAppointments failed: $error',
        name: 'ClientController',
      );
      state = state.copyWith(
          isLoadingAppointments: false,
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> cancelAppointment(int id) async {
    try {
      await _ref.read(clientRepositoryProvider).cancelAppointment(id);
      state = state.copyWith(infoMessage: 'Запись отменена');
      await loadMyAppointments();
    } catch (error) {
      state = state.copyWith(
          errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  int get currentMasterIdFromToken {
    final auth = _ref.read(authControllerProvider);
    return decodeJwtPayload(auth.token).userId ?? 0;
  }

  void clearMessage() => state = state.copyWith(clearMessages: true);
}

final clientControllerProvider =
    StateNotifierProvider<ClientController, ClientState>((ref) {
  return ClientController(ref);
});
