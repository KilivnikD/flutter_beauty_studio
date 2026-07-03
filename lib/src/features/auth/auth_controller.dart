import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/app_models.dart';
import '../../core/providers.dart';
import '../../core/utils/jwt_utils.dart';

class AuthState {
  const AuthState({
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.password = '',
    this.isLoading = false,
    this.isBootstrapping = true,
    this.errorMessage,
    this.user,
    this.token,
  });

  final String fullName;
  final String phone;
  final String email;
  final String password;
  final bool isLoading;
  final bool isBootstrapping;
  final String? errorMessage;
  final UserDto? user;
  final String? token;

  bool get isAuthenticated => payload.isUsable;
  JwtPayload get payload => decodeJwtPayload(token);
  UserRole? get role => payload.role;
  int? get userId => payload.userId;

  AuthState copyWith({
    String? fullName,
    String? phone,
    String? email,
    String? password,
    bool? isLoading,
    bool? isBootstrapping,
    String? errorMessage,
    bool clearError = false,
    UserDto? user,
    String? token,
    bool clearToken = false,
  }) {
    return AuthState(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      isBootstrapping: isBootstrapping ?? this.isBootstrapping,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      user: user ?? this.user,
      token: clearToken ? null : token ?? this.token,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthState()) {
    bootstrap();
  }

  final Ref _ref;

  Future<void> bootstrap() async {
    final token = await _ref.read(authRepositoryProvider).readToken();
    if (isJwtTokenUsable(token)) {
      state = state.copyWith(
        token: token,
        isBootstrapping: false,
        clearError: true,
      );
      return;
    }
    if (token != null && token.isNotEmpty) {
      await _ref.read(authRepositoryProvider).logout();
    }
    state = state.copyWith(
      isBootstrapping: false,
      clearToken: true,
      clearError: true,
    );
  }

  void updateFullName(String value) => state = state.copyWith(fullName: value, clearError: true);
  void updatePhone(String value) => state = state.copyWith(phone: value, clearError: true);
  void updateEmail(String value) => state = state.copyWith(email: value, clearError: true);
  void updatePassword(String value) => state = state.copyWith(password: value, clearError: true);
  void clearError() => state = state.copyWith(clearError: true);

  Future<void> login() async {
    if (state.isLoading) return;
    if (state.email.trim().isEmpty || state.password.isEmpty) {
      state = state.copyWith(errorMessage: 'Заполните email и пароль');
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final auth = await _ref.read(authRepositoryProvider).login(
            email: state.email.trim(),
            password: state.password,
          );
      if (!isJwtTokenUsable(auth.token)) {
        await _ref.read(authRepositoryProvider).logout();
        state = state.copyWith(
          isLoading: false,
          clearToken: true,
          errorMessage: 'Не удалось подтвердить сессию. Войдите снова.',
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        user: auth.user,
        token: auth.token,
        clearError: true,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> register() async {
    if (state.isLoading) return;
    if ([state.fullName, state.phone, state.email, state.password].any((e) => e.trim().isEmpty)) {
      state = state.copyWith(errorMessage: 'Заполните все поля');
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final auth = await _ref.read(authRepositoryProvider).register(
            fullName: state.fullName.trim(),
            phone: state.phone.trim(),
            email: state.email.trim(),
            password: state.password,
          );
      if (!isJwtTokenUsable(auth.token)) {
        await _ref.read(authRepositoryProvider).logout();
        state = state.copyWith(
          isLoading: false,
          clearToken: true,
          errorMessage: 'Не удалось подтвердить сессию. Войдите снова.',
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        user: auth.user,
        token: auth.token,
        clearError: true,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> logout() async {
    await _ref.read(authRepositoryProvider).logout();
    state = const AuthState(isBootstrapping: false);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref);
});
