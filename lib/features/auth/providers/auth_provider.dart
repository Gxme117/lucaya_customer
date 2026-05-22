import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/core/storage/secure_storage.dart';
import 'package:lucaya_customer/features/auth/models/user_model.dart';
import 'package:lucaya_customer/features/auth/services/auth_service.dart';

// ── State ──────────────────────────────────────────────────────────────────────

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String?    error;
  final bool       loading;

  const AuthState({
    this.status  = AuthStatus.initial,
    this.user,
    this.error,
    this.loading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel?  user,
    String?     error,
    bool?       loading,
  }) => AuthState(
    status:  status  ?? this.status,
    user:    user    ?? this.user,
    error:   error,
    loading: loading ?? this.loading,
  );
}

// ── Notifier ───────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;

  AuthNotifier(this._service) : super(const AuthState()) {
    _restore();
  }

  Future<void> _restore() async {
    final token    = await SecureStorage.getAccessToken();
    final userJson = await SecureStorage.getUser();
    if (token != null && userJson != null) {
      try {
        final user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        state = state.copyWith(status: AuthStatus.authenticated, user: user);
        // Silently refresh from server
        final fresh = await _service.getMe();
        if (fresh != null) state = state.copyWith(user: fresh);
      } catch (_) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final user = await _service.login(email, password);
      state = state.copyWith(
        status:  AuthStatus.authenticated,
        user:    user,
        loading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final user = await _service.register(
        fullName: fullName, email: email,
        password: password, phone: phone,
      );
      state = state.copyWith(
        status:  AuthStatus.authenticated,
        user:    user,
        loading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> socialLogin({
    required String provider,
    required String token,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final user = await _service.socialLogin(provider: provider, token: token);
      state = state.copyWith(
        status:  AuthStatus.authenticated,
        user:    user,
        loading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.read(authServiceProvider)),
);
