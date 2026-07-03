import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage(this._storage);

  static const tokenKey = 'jwt_token';
  final FlutterSecureStorage _storage;
  String? _cachedToken;

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    await _storage.write(key: tokenKey, value: token);
  }

  Future<String?> readToken() async {
    final cachedToken = _cachedToken;
    if (cachedToken != null) return cachedToken;
    final storedToken = await _storage.read(key: tokenKey);
    _cachedToken = storedToken;
    return storedToken;
  }

  Future<void> clearToken() async {
    _cachedToken = null;
    await _storage.delete(key: tokenKey);
  }
}
