import 'dart:io';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../core/models/app_models.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';

class ApiException implements Exception {
  ApiException(this.code, this.message);

  final int? code;
  final String message;

  @override
  String toString() => message;
}

String _extractError(DioException error) {
  final statusCode = error.response?.statusCode;
  final data = error.response?.data;
  if (data is Map<String, dynamic>) {
    return (data['error'] ?? data['message'] ?? error.message ?? 'Ошибка сети')
        .toString();
  }
  if (data is String && data.trim().isNotEmpty) {
    final trimmed = data.trimLeft();
    if (trimmed.startsWith('<!DOCTYPE html') || trimmed.startsWith('<html')) {
      return switch (statusCode) {
        502 => 'Сервер временно недоступен. Повторите попытку позже.',
        503 => 'Сервис временно недоступен. Повторите попытку позже.',
        504 => 'Сервер не ответил вовремя. Повторите попытку позже.',
        _ =>
          'Ошибка сервера${statusCode != null ? ' ($statusCode)' : ''}. Повторите попытку позже.',
      };
    }
    return data;
  }
  if (statusCode != null && statusCode >= 500) {
    return 'Ошибка сервера ($statusCode). Повторите попытку позже.';
  }
  return error.message ?? 'Ошибка сети';
}

class AuthRepository {
  AuthRepository(this._client, this._tokenStorage);

  final ApiClient _client;
  final TokenStorage _tokenStorage;

  Future<AuthResponse> login(
      {required String email, required String password}) async {
    try {
      final response = await _client.dio.post('auth/login', data: {
        'email': email,
        'password': password,
      });
      final auth = AuthResponse.fromJson(response.data as Map<String, dynamic>);
      await _tokenStorage.saveToken(auth.token);
      return auth;
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<AuthResponse> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post('auth/register', data: {
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'password': password,
      });
      final auth = AuthResponse.fromJson(response.data as Map<String, dynamic>);
      await _tokenStorage.saveToken(auth.token);
      return auth;
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> logout() => _tokenStorage.clearToken();
  Future<String?> readToken() => _tokenStorage.readToken();
}

class AdminRepository {
  AdminRepository(this._client);

  final ApiClient _client;

  Future<List<UserAdminDto>> loadUsers() async {
    try {
      final response = await _client.dio.get('admin/users');
      return _extractListPayload(response.data)
          .map((e) => UserAdminDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> updateUserRole(int userId, UserRole role) async {
    try {
      await _client.dio
          .patch('admin/users/$userId/role', data: {'role': roleToApi(role)});
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> createServiceCategory(
      {required String name, required String description}) async {
    try {
      await _client.dio.post('admin/services', data: {
        'name': name,
        'description': description,
      });
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<MasterScheduleIntervalDto>> loadMasterSchedule(
      int masterId) async {
    try {
      final response =
          await _client.dio.get('admin/masters/$masterId/schedule');
      return _extractListPayload(response.data)
          .map((e) =>
              MasterScheduleIntervalDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }
}

class MasterRepository {
  MasterRepository(this._client);

  final ApiClient _client;

  Future<List<MasterAppointmentDto>> loadAppointments() async {
    try {
      final response = await _client.dio.get('master/appointments');
      return _extractListPayload(response.data)
          .map((e) => MasterAppointmentDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> updateAppointmentStatus(
      int appointmentId, AppointmentStatus status) async {
    try {
      await _client.dio
          .patch('master/appointments/$appointmentId/status', data: {
        'status': appointmentStatusToApi(status),
      });
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<ServiceCategoryDto>> loadServiceCategories() async {
    try {
      final response = await _client.dio.get('services');
      return _extractListPayload(response.data)
          .map((e) => ServiceCategoryDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<MasterServiceDto>> loadServices() async {
    try {
      final response = await _client.dio.get('master/services');
      return _extractListPayload(response.data)
          .map((e) => MasterServiceDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> createService({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int durationMinutes,
  }) async {
    try {
      await _client.dio.post('master/services', data: {
        'categoryId': categoryId,
        'name': name,
        'description': description.isEmpty ? null : description,
        'price': price,
        'durationMinutes': durationMinutes,
      });
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> deleteService(int id) async {
    try {
      await _client.dio.delete('master/services/$id');
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<MasterScheduleIntervalDto>> loadSchedule() async {
    try {
      final response = await _client.dio.get('master/schedule');
      final rawList = _extractListPayload(response.data);
      developer.log(
        'master/schedule raw response: ${response.data}',
        name: 'MasterRepository',
      );
      developer.log(
        'master/schedule extracted rawList length: ${rawList.length}',
        name: 'MasterRepository',
      );
      final schedule = rawList
          .map((e) =>
              MasterScheduleIntervalDto.fromJson(e as Map<String, dynamic>))
          .toList();
      developer.log(
        'master/schedule parsed intervals length: ${schedule.length}',
        name: 'MasterRepository',
      );
      return schedule;
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> createScheduleInterval({
    required int masterId,
    required String workDate,
    required String startTime,
    required String endTime,
  }) async {
    try {
      developer.log(
        'createScheduleInterval payload: masterId=$masterId, workDate=$workDate, startTime=$startTime, endTime=$endTime',
        name: 'MasterRepository',
      );
      await _client.dio.post('master/schedule', data: {
        'masterId': masterId,
        'workDate': workDate,
        'startTime': startTime,
        'endTime': endTime,
      });
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> deleteScheduleInterval(int id) async {
    try {
      await _client.dio.delete('master/schedule/$id');
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<UserSummaryDto> loadUserById(int id) async {
    try {
      final response = await _client.dio.get('users/$id');
      return UserSummaryDto.fromJson(_extractMapPayload(response.data));
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<PortfolioImageDto>> loadPortfolio() async {
    try {
      final response = await _client.dio.get('master/portfolio');
      return _extractListPayload(response.data)
          .map((e) => PortfolioImageDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> uploadPortfolioImage(XFile file) async {
    try {
      final form = FormData.fromMap({
        'image': await MultipartFile.fromFile(File(file.path).path,
            filename: file.name),
      });
      await _client.dio.post('master/portfolio', data: form);
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> deletePortfolioImage(int id) async {
    try {
      await _client.dio.delete('master/portfolio/$id');
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }
}

class ClientRepository {
  ClientRepository(this._client);

  final ApiClient _client;

  Future<List<ServiceCategoryDto>> loadServiceCategories() async {
    try {
      final response = await _client.dio.get('services');
      return _extractListPayload(response.data)
          .map((e) => ServiceCategoryDto.fromJson(e as Map<String, dynamic>))
          .where((e) => e.isActive)
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<ClientMasterDto>> loadMasters() async {
    try {
      final response = await _client.dio.get('masters');
      return _extractListPayload(response.data)
          .map((e) => ClientMasterDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<ClientMasterDto> loadMasterById(int id) async {
    try {
      final response = await _client.dio.get('masters/$id');
      return ClientMasterDto.fromJson(_extractMapPayload(response.data));
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<ClientMasterServiceDto>> loadMasterServices(int masterId,
      {int? categoryId}) async {
    try {
      final response = await _client.dio.get(
        'masters/$masterId/services',
        queryParameters: categoryId == null ? null : {'categoryId': categoryId},
      );
      return _extractListPayload(response.data)
          .map(
              (e) => ClientMasterServiceDto.fromJson(e as Map<String, dynamic>))
          .where((e) => e.isActive)
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<AvailableSlotDto>> loadAvailableSlots({
    required int masterId,
    required String date,
    required int slotMinutes,
  }) async {
    try {
      final response = await _client.dio.get(
        'masters/$masterId/available-slots',
        queryParameters: {'date': date, 'slotMinutes': slotMinutes},
      );
      return _extractListPayload(response.data)
          .map((e) => AvailableSlotDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> createAppointment({
    required int masterId,
    required int masterServiceId,
    required String startDatetime,
  }) async {
    try {
      await _client.dio.post('appointments', data: {
        'masterId': masterId,
        'masterServiceId': masterServiceId,
        'startDatetime': startDatetime,
      });
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<AppointmentDto>> loadAppointments() async {
    try {
      final response = await _client.dio.get('appointments/my');
      final rawList = _extractListPayload(response.data);
      developer.log(
        'appointments/my raw response: ${response.data}',
        name: 'ClientRepository',
      );
      developer.log(
        'appointments/my extracted rawList length: ${rawList.length}',
        name: 'ClientRepository',
      );
      final appointments = rawList
          .map((e) => AppointmentDto.fromJson(e as Map<String, dynamic>))
          .toList();
      developer.log(
        'appointments/my parsed appointments length: ${appointments.length}',
        name: 'ClientRepository',
      );
      return appointments;
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<void> cancelAppointment(int id) async {
    try {
      await _client.dio.patch('appointments/$id/cancel');
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }

  Future<List<PortfolioImageDto>> loadMasterPortfolio(int masterId) async {
    try {
      final response = await _client.dio.get('masters/$masterId/portfolio');
      return _extractListPayload(response.data)
          .map((e) => PortfolioImageDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.response?.statusCode, _extractError(e));
    }
  }
}

List _extractListPayload(dynamic data) {
  if (data is List) return data;
  if (data is Map<String, dynamic>) {
    final nested = data['items'] ??
        data['data'] ??
        data['results'] ??
        data['records'] ??
        data['rows'] ??
        data['list'] ??
        data['payload'] ??
        data['content'] ??
        data['users'] ??
        data['masters'] ??
        data['services'] ??
        data['categories'] ??
        data['schedule'] ??
        data['scheduleItems'] ??
        data['scheduleIntervals'] ??
        data['masterSchedule'] ??
        data['intervals'] ??
        data['portfolio'] ??
        data['images'] ??
        data['slots'] ??
        data['appointments'] ??
        data['bookings'];
    if (nested is List) return nested;
    if (nested is Map<String, dynamic>) return _extractListPayload(nested);
    for (final value in data.values) {
      if (value is List) return value;
      if (value is Map<String, dynamic>) {
        final extracted = _extractListPayload(value);
        if (extracted.isNotEmpty) return extracted;
      }
    }
  }
  return const [];
}

Map<String, dynamic> _extractMapPayload(dynamic data) {
  if (data is Map<String, dynamic>) {
    final nested = data['item'] ??
        data['data'] ??
        data['payload'] ??
        data['result'] ??
        data['content'] ??
        data['user'] ??
        data['master'] ??
        data['service'] ??
        data['appointment'];
    if (nested is Map<String, dynamic>) return nested;
    for (final value in data.values) {
      if (value is Map<String, dynamic>) return value;
    }
    return data;
  }
  return const {};
}
