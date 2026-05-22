import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/core/constants/api_constants.dart';
import 'package:lucaya_customer/core/errors/api_exception.dart';
import 'package:lucaya_customer/core/network/api_client.dart';
import 'package:lucaya_customer/core/storage/secure_storage.dart';
import 'package:lucaya_customer/features/auth/models/user_model.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.read(apiClientProvider)),
);

class AuthService {
  final ApiClient _client;
  AuthService(this._client);

  Future<UserModel> login(String email, String password) async {
    try {
      final res = await _client.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final data = res.data as Map<String, dynamic>;
      await SecureStorage.saveTokens(
        access:  data['access_token'] as String,
        refresh: data['refresh_token'] as String,
      );
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await SecureStorage.saveUser(jsonEncode(user.toJson()));
      return user;
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final res = await _client.post(
        ApiConstants.register,
        data: {
          'full_name': fullName,
          'email':     email,
          'password':  password,
          'phone':     phone,
          'role':      'customer',
        },
      );
      final data = res.data as Map<String, dynamic>;
      await SecureStorage.saveTokens(
        access:  data['access_token'] as String,
        refresh: data['refresh_token'] as String,
      );
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await SecureStorage.saveUser(jsonEncode(user.toJson()));
      return user;
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel?> getMe() async {
    try {
      final res  = await _client.get(ApiConstants.me);
      final user = UserModel.fromJson(res.data as Map<String, dynamic>);
      await SecureStorage.saveUser(jsonEncode(user.toJson()));
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<UserModel> socialLogin({
    required String provider,
    required String token,
  }) async {
    try {
      final res = await _client.post(
        '/auth/social',
        data: {'provider': provider, 'token': token, 'role': 'customer'},
      );
      final data = res.data as Map<String, dynamic>;
      await SecureStorage.saveTokens(
        access:  data['access_token'] as String,
        refresh: data['refresh_token'] as String,
      );
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await SecureStorage.saveUser(jsonEncode(user.toJson()));
      return user;
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() => SecureStorage.clearAll();
}
