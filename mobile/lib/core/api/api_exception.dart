import 'package:dio/dio.dart';

/// User-friendly exception wrapping HTTP and network errors.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDioException(
    DioException error, {
    String fallbackMessage = 'Something went wrong. Please try again.',
  }) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const ApiException(
        'Cannot reach the server. Check that the backend is running.',
      );
    }

    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (statusCode == 422 && data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map<String, dynamic> && first['msg'] is String) {
          return ApiException(first['msg'] as String, statusCode: statusCode);
        }
      }
    }

    if (data is Map<String, dynamic> && data['detail'] is String) {
      return ApiException(data['detail'] as String, statusCode: statusCode);
    }

    return ApiException(fallbackMessage, statusCode: statusCode);
  }

  @override
  String toString() => message;
}
