import 'package:dio/dio.dart';

import '../../../core/api/api_exception.dart';
import '../domain/search_result.dart';
import 'search_repository.dart';

/// Real API implementation of [SearchRepository] backed by GET /offerings/search.
class ApiSearchRepository implements SearchRepository {
  ApiSearchRepository(this._dio);

  final Dio _dio;
  CancelToken? _activeCancelToken;

  @override
  Future<List<SearchResult>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    final boundedQuery =
        trimmed.length > 150 ? trimmed.substring(0, 150) : trimmed;

    _activeCancelToken?.cancel('Superseded by a newer search');
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    try {
      final response = await _dio.get<List<dynamic>>(
        '/offerings/search',
        queryParameters: {'q': boundedQuery},
        cancelToken: cancelToken,
      );
      final data = response.data ?? const [];
      return data
          .map((item) => SearchResult.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        return const [];
      }
      throw ApiException.fromDioException(
        error,
        fallbackMessage: 'Search failed. Please try again.',
      );
    }
  }
}
