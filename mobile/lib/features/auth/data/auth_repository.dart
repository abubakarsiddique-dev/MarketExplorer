import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../domain/auth_session.dart';

/// Handles authentication requests against the MarketExplorer backend.
class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException('Login failed');
      }
      return AuthSession.fromJson(data);
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null &&
          statusCode >= 400 &&
          statusCode < 500 &&
          statusCode != 422) {
        throw ApiException('Login failed', statusCode: statusCode);
      }
      throw ApiException.fromDioException(
        error,
        fallbackMessage: 'Login failed',
      );
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});
