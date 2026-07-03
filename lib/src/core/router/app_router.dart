import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_screen.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/client/client_screen.dart';
import '../../features/master/master_screen.dart';
import '../../core/models/app_models.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  String? redirect(BuildContext context, GoRouterState state) {
    final auth = ref.read(authControllerProvider);
    if (auth.isBootstrapping) return null;
    final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';
    if (!auth.isAuthenticated) {
      return loggingIn ? null : '/login';
    }
    final role = auth.role;
    String target;
    if (role == UserRole.admin) {
      target = '/admin';
    } else if (role == UserRole.master) {
      target = '/master';
    } else {
      target = '/client';
    }
    if (loggingIn || state.matchedLocation == '/') return target;
    if (state.matchedLocation.startsWith('/admin') && role != UserRole.admin) return target;
    if (state.matchedLocation.startsWith('/master') && role != UserRole.master) return target;
    if (state.matchedLocation.startsWith('/client') && role != UserRole.client) return target;
    return null;
  }

  final router = GoRouter(
    initialLocation: '/login',
    redirect: redirect,
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminScreen()),
      GoRoute(path: '/master', builder: (_, __) => const MasterScreen()),
      GoRoute(path: '/client', builder: (_, __) => const ClientScreen()),
    ],
  );

  ref.listen<AuthState>(authControllerProvider, (_, __) {
    router.refresh();
  });

  return router;
});
