import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_exception.dart';

void main() {
  group('ApiException.fromDioException', () {
    final requestOptions = RequestOptions(path: '/test');

    test('maps connectionError to network message', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionError,
      );

      final result = ApiException.fromDioException(error);

      expect(
        result.message,
        'Cannot reach the server. Check that the backend is running.',
      );
      expect(result.statusCode, isNull);
    });

    test('maps timeout to network message', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.receiveTimeout,
      );

      final result = ApiException.fromDioException(error);

      expect(
        result.message,
        'Cannot reach the server. Check that the backend is running.',
      );
    });

    test('maps 422 with detail list to first msg', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 422,
          data: {
            'detail': [
              {
                'loc': ['query', 'q'],
                'msg': 'String should have at least 1 character',
                'type': 'string_too_short',
              },
            ],
          },
        ),
      );

      final result = ApiException.fromDioException(error);

      expect(result.message, 'String should have at least 1 character');
      expect(result.statusCode, 422);
    });

    test('maps 4xx with String detail', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 404,
          data: {'detail': 'Offering not found'},
        ),
      );

      final result = ApiException.fromDioException(error);

      expect(result.message, 'Offering not found');
      expect(result.statusCode, 404);
    });

    test('uses fallbackMessage for unrecognized errors', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 500,
          data: 'Internal Server Error',
        ),
      );

      final result = ApiException.fromDioException(
        error,
        fallbackMessage: 'Custom fallback',
      );

      expect(result.message, 'Custom fallback');
      expect(result.statusCode, 500);
    });
  });
}
