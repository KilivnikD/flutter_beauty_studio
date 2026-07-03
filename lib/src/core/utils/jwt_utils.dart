import 'dart:convert';

import '../models/app_models.dart';

class JwtPayload {
  const JwtPayload({this.role, this.userId, this.expiresAt});

  final UserRole? role;
  final int? userId;
  final DateTime? expiresAt;

  bool get hasRequiredClaims => role != null;
  bool get isExpired {
    final expiresAtValue = expiresAt;
    if (expiresAtValue == null) return false;
    return !expiresAtValue.isAfter(DateTime.now().toUtc());
  }

  bool get isUsable => hasRequiredClaims && !isExpired;
}

JwtPayload decodeJwtPayload(String? token) {
  if (token == null || token.isEmpty) return const JwtPayload();
  final parts = token.split('.');
  if (parts.length != 3) return const JwtPayload();
  try {
    final normalized = base64Url.normalize(parts[1]);
    final decoded = utf8.decode(base64Url.decode(normalized));
    final json = jsonDecode(decoded) as Map<String, dynamic>;
    final rawRole = json['role']?.toString();
    final rawUserId = json['id'] ?? json['userId'] ?? json['sub'];
    final rawExpiresAt = json['exp'];
    return JwtPayload(
      role: rawRole == null ? null : roleFromApi(rawRole),
      userId: int.tryParse(rawUserId?.toString() ?? ''),
      expiresAt: _parseJwtExpiry(rawExpiresAt),
    );
  } catch (_) {
    return const JwtPayload();
  }
}

bool isJwtTokenUsable(String? token) => decodeJwtPayload(token).isUsable;

DateTime? _parseJwtExpiry(dynamic rawValue) {
  if (rawValue is num) {
    return DateTime.fromMillisecondsSinceEpoch(
      rawValue.toInt() * 1000,
      isUtc: true,
    );
  }
  if (rawValue is String) {
    final seconds = int.tryParse(rawValue);
    if (seconds != null) {
      return DateTime.fromMillisecondsSinceEpoch(
        seconds * 1000,
        isUtc: true,
      );
    }
    return DateTime.tryParse(rawValue)?.toUtc();
  }
  return null;
}
