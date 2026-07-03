enum UserRole { client, master, admin }

enum AppointmentStatus { created, confirmed, cancelled, completed }

String roleToApi(UserRole role) => role.name.toUpperCase();
UserRole roleFromApi(String value) {
  switch (value.toUpperCase()) {
    case 'ADMIN':
      return UserRole.admin;
    case 'MASTER':
      return UserRole.master;
    default:
      return UserRole.client;
  }
}

AppointmentStatus appointmentStatusFromApi(String value) {
  switch (value.toUpperCase()) {
    case 'CONFIRMED':
      return AppointmentStatus.confirmed;
    case 'CANCELLED':
      return AppointmentStatus.cancelled;
    case 'COMPLETED':
      return AppointmentStatus.completed;
    default:
      return AppointmentStatus.created;
  }
}

String appointmentStatusToApi(AppointmentStatus status) =>
    status.name.toUpperCase();

class UserDto {
  const UserDto({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
  });

  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String role;

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
        id: json['id'] as int,
        fullName: (json['fullName'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
        role: (json['role'] ?? 'CLIENT') as String,
      );
}

class AuthResponse {
  const AuthResponse({required this.token, required this.user});

  final String token;
  final UserDto user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    if (rawUser is Map<String, dynamic>) {
      return AuthResponse(
        token: json['token'] as String,
        user: UserDto.fromJson(rawUser),
      );
    }

    return AuthResponse(
      token: json['token'] as String,
      user: UserDto(
        id: (json['userId'] ?? json['id'] ?? 0) as int,
        fullName: (json['fullName'] ?? json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
        role: (json['role'] ?? 'CLIENT') as String,
      ),
    );
  }
}

class UserAdminDto {
  const UserAdminDto({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.name,
    this.phone,
  });

  final int id;
  final String? fullName;
  final String? name;
  final String email;
  final String? phone;
  final UserRole role;

  String get displayName => fullName ?? name ?? 'Пользователь';

  factory UserAdminDto.fromJson(Map<String, dynamic> json) => UserAdminDto(
        id: _readInt(json, const ['id']),
        fullName: _readNullableString(json, const ['fullName']),
        name: _readNullableString(json, const ['name']),
        email: _readString(json, const ['email']),
        phone: _readNullableString(json, const ['phone']),
        role:
            roleFromApi(_readString(json, const ['role'], fallback: 'CLIENT')),
      );
}

class ServiceCategoryDto {
  const ServiceCategoryDto({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    this.createdAt,
  });

  final int id;
  final String name;
  final String? description;
  final bool isActive;
  final String? createdAt;

  factory ServiceCategoryDto.fromJson(Map<String, dynamic> json) =>
      ServiceCategoryDto(
        id: _readInt(json, const ['id']),
        name: _readString(json, const ['name']),
        description: _readNullableString(json, const ['description']),
        isActive: _readBool(json, const ['isActive'], fallback: true),
        createdAt: _readNullableString(json, const ['createdAt']),
      );
}

class MasterScheduleIntervalDto {
  const MasterScheduleIntervalDto({
    required this.id,
    required this.masterId,
    required this.workDate,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  final int id;
  final int masterId;
  final String workDate;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  factory MasterScheduleIntervalDto.fromJson(Map<String, dynamic> json) =>
      MasterScheduleIntervalDto(
        id: _readInt(
          _readNestedMap(
                json,
                const ['interval', 'scheduleInterval', 'schedule'],
              ) ??
              json,
          const ['id'],
        ),
        masterId: _readInt(
          _readNestedMap(
                json,
                const ['interval', 'scheduleInterval', 'schedule'],
              ) ??
              json,
          const ['masterId'],
          nested: _readNestedMap(json, const ['master']),
          allowNestedId: true,
        ),
        workDate: _readStringFromSources([
          _readNestedMap(
              json, const ['interval', 'scheduleInterval', 'schedule']),
          json,
        ], const [
          'workDate',
          'date',
          'workDay',
        ]),
        startTime: _readStringFromSources([
          _readNestedMap(
              json, const ['interval', 'scheduleInterval', 'schedule']),
          json,
        ], const [
          'startTime',
          'start',
          'startAt',
          'startDatetime',
        ]),
        endTime: _readStringFromSources([
          _readNestedMap(
              json, const ['interval', 'scheduleInterval', 'schedule']),
          json,
        ], const [
          'endTime',
          'end',
          'endAt',
          'endDatetime',
        ]),
        isAvailable: _readBool(json, const ['isAvailable'], fallback: false),
      );
}

class MasterAppointmentDto {
  const MasterAppointmentDto({
    required this.id,
    required this.userId,
    required this.masterId,
    required this.masterServiceId,
    required this.startDatetime,
    required this.endDatetime,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final int masterId;
  final int masterServiceId;
  final String startDatetime;
  final String endDatetime;
  final AppointmentStatus status;
  final String createdAt;

  factory MasterAppointmentDto.fromJson(Map<String, dynamic> json) {
    final base = _readNestedMap(json, const ['appointment']) ?? json;
    final master = _readNestedMap(base, const ['master']);
    final client = _readNestedMap(base, const ['client', 'user']);
    final masterService = _readNestedMap(base, const ['masterService']);
    final service = _readNestedMap(base, const ['service']);

    return MasterAppointmentDto(
      id: _readInt(base, const ['id']),
      userId: _readInt(
        base,
        const ['userId', 'clientId'],
        nested: client,
        allowNestedId: true,
      ),
      masterId: _readInt(
        base,
        const ['masterId'],
        nested: master,
        allowNestedId: true,
      ),
      masterServiceId: _readInt(
        base,
        const ['masterServiceId', 'serviceId'],
        nested: masterService ?? service,
        allowNestedId: true,
      ),
      startDatetime: _readString(
        base,
        const ['startDatetime', 'start', 'startTime', 'startsAt'],
      ),
      endDatetime: _readString(
        base,
        const ['endDatetime', 'end', 'endTime', 'endsAt'],
      ),
      status: appointmentStatusFromApi(
          _readString(base, const ['status'], fallback: 'CREATED')),
      createdAt: _readString(
        base,
        const ['createdAt', 'created', 'createdOn'],
        fallback: '',
      ),
    );
  }
}

class MasterServiceDto {
  const MasterServiceDto({
    required this.id,
    required this.masterId,
    required this.category,
    required this.name,
    required this.price,
    required this.durationMinutes,
    required this.isActive,
    this.description,
    this.createdAt,
  });

  final int id;
  final int masterId;
  final ServiceCategoryDto category;
  final String name;
  final String? description;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final String? createdAt;

  factory MasterServiceDto.fromJson(Map<String, dynamic> json) {
    final categoryJson = _readNestedMap(json, const ['category']) ??
        {
          'id': _readInt(json, const ['categoryId']),
          'name': _readString(json, const ['categoryName']),
        };

    return MasterServiceDto(
      id: _readInt(json, const ['id']),
      masterId: _readInt(
        json,
        const ['masterId'],
        nested: _readNestedMap(json, const ['master']),
        allowNestedId: true,
      ),
      category: ServiceCategoryDto.fromJson(categoryJson),
      name: _readString(json, const ['name']),
      description: _readNullableString(json, const ['description']),
      price: _readDouble(json, const ['price']),
      durationMinutes: _readInt(json, const ['durationMinutes']),
      isActive: _readBool(json, const ['isActive'], fallback: true),
      createdAt: _readNullableString(json, const ['createdAt']),
    );
  }
}

class ClientMasterDto {
  const ClientMasterDto({required this.id, required this.fullName});

  final int id;
  final String fullName;

  factory ClientMasterDto.fromJson(Map<String, dynamic> json) =>
      ClientMasterDto(
        id: _readInt(json, const ['id']),
        fullName: _readString(json, const ['fullName', 'name', 'displayName']),
      );
}

class ClientMasterServiceDto {
  const ClientMasterServiceDto({
    required this.id,
    required this.masterId,
    required this.category,
    required this.name,
    required this.price,
    required this.durationMinutes,
    required this.isActive,
    this.description,
    this.createdAt,
  });

  final int id;
  final int masterId;
  final ServiceCategoryDto category;
  final String name;
  final String? description;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final String? createdAt;

  factory ClientMasterServiceDto.fromJson(Map<String, dynamic> json) {
    final categoryJson = _readNestedMap(json, const ['category']) ??
        {
          'id': _readInt(json, const ['categoryId']),
          'name': _readString(json, const ['categoryName']),
        };

    return ClientMasterServiceDto(
      id: _readInt(json, const ['id']),
      masterId: _readInt(
        json,
        const ['masterId'],
        nested: _readNestedMap(json, const ['master']),
        allowNestedId: true,
      ),
      category: ServiceCategoryDto.fromJson(categoryJson),
      name: _readString(json, const ['name']),
      description: _readNullableString(json, const ['description']),
      price: _readDouble(json, const ['price']),
      durationMinutes: _readInt(json, const ['durationMinutes']),
      isActive: _readBool(json, const ['isActive'], fallback: true),
      createdAt: _readNullableString(json, const ['createdAt']),
    );
  }
}

class AvailableSlotDto {
  const AvailableSlotDto({required this.start, required this.end});

  final String start;
  final String end;

  factory AvailableSlotDto.fromJson(Map<String, dynamic> json) =>
      AvailableSlotDto(
        start: _readString(json, const ['start', 'startDatetime', 'startsAt']),
        end: _readString(json, const ['end', 'endDatetime', 'endsAt']),
      );
}

class AppointmentDto {
  const AppointmentDto({
    required this.id,
    required this.userId,
    required this.masterId,
    required this.masterServiceId,
    required this.startDatetime,
    required this.endDatetime,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final int masterId;
  final int masterServiceId;
  final String startDatetime;
  final String endDatetime;
  final AppointmentStatus status;
  final String createdAt;

  factory AppointmentDto.fromJson(Map<String, dynamic> json) {
    final base = _readNestedMap(json, const ['appointment']) ?? json;
    final master = _readNestedMap(base, const ['master']);
    final client = _readNestedMap(base, const ['client', 'user']);
    final masterService = _readNestedMap(base, const ['masterService']);
    final service = _readNestedMap(base, const ['service']);

    return AppointmentDto(
      id: _readInt(base, const ['id']),
      userId: _readInt(
        base,
        const ['userId', 'clientId'],
        nested: client,
        allowNestedId: true,
      ),
      masterId: _readInt(
        base,
        const ['masterId'],
        nested: master,
        allowNestedId: true,
      ),
      masterServiceId: _readInt(
        base,
        const ['masterServiceId', 'serviceId'],
        nested: masterService ?? service,
        allowNestedId: true,
      ),
      startDatetime: _readString(
        base,
        const ['startDatetime', 'start', 'startTime', 'startsAt'],
      ),
      endDatetime: _readString(
        base,
        const ['endDatetime', 'end', 'endTime', 'endsAt'],
      ),
      status: appointmentStatusFromApi(
        _readString(base, const ['status'], fallback: 'CREATED'),
      ),
      createdAt: _readString(
        base,
        const ['createdAt', 'created', 'createdOn'],
        fallback: '',
      ),
    );
  }
}

class PortfolioImageDto {
  const PortfolioImageDto({
    required this.id,
    required this.masterId,
    required this.contentType,
    required this.createdAt,
    this.fileUrl,
  });

  final int id;
  final int masterId;
  final String contentType;
  final String createdAt;
  final String? fileUrl;

  factory PortfolioImageDto.fromJson(Map<String, dynamic> json) =>
      PortfolioImageDto(
        id: _readInt(json, const ['id']),
        masterId: _readInt(json, const ['masterId']),
        contentType: _readString(json, const ['contentType'], fallback: ''),
        createdAt:
            _readString(json, const ['createdAt', 'created'], fallback: ''),
        fileUrl: _readNullableString(json, const ['fileUrl', 'url']),
      );
}

class UserSummaryDto {
  const UserSummaryDto({required this.id, required this.fullName});

  final int id;
  final String fullName;

  factory UserSummaryDto.fromJson(Map<String, dynamic> json) => UserSummaryDto(
        id: _readInt(json, const ['id']),
        fullName: _readString(json, const ['fullName', 'name']),
      );
}

int _readInt(
  Map<String, dynamic> json,
  List<String> keys, {
  int fallback = 0,
  Map<String, dynamic>? nested,
  bool allowNestedId = false,
}) {
  for (final source in [json, if (nested != null) nested]) {
    for (final key in keys) {
      final value = source[key];
      if (value is num) return value.toInt();
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
  }
  if (allowNestedId && nested != null) {
    final nestedId = nested['id'];
    if (nestedId is num) return nestedId.toInt();
    if (nestedId is String) {
      final parsed = int.tryParse(nestedId);
      if (parsed != null) return parsed;
    }
  }
  return fallback;
}

double _readDouble(
  Map<String, dynamic> json,
  List<String> keys, {
  double fallback = 0,
}) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) {
      final normalized = value.replaceAll(',', '.');
      final parsed = double.tryParse(normalized);
      if (parsed != null) return parsed;
    }
  }
  return fallback;
}

bool _readBool(
  Map<String, dynamic> json,
  List<String> keys, {
  bool fallback = false,
}) {
  for (final key in keys) {
    final value = json[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
  }
  return fallback;
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  return _readStringFromSources([json], keys, fallback: fallback);
}

String _readStringFromSources(
  List<Map<String, dynamic>?> sources,
  List<String> keys, {
  String fallback = '',
}) {
  for (final source in sources) {
    if (source == null) continue;
    for (final key in keys) {
      final value = source[key];
      if (value is String && value.isNotEmpty) return value;
    }
  }
  return fallback;
}

String? _readNullableString(
  Map<String, dynamic> json,
  List<String> keys,
) {
  final value = _readString(json, keys);
  return value.isEmpty ? null : value;
}

Map<String, dynamic>? _readNestedMap(
  Map<String, dynamic> json,
  List<String> keys,
) {
  for (final key in keys) {
    final value = json[key];
    if (value is Map<String, dynamic>) return value;
  }
  return null;
}
