import 'package:dio/dio.dart';

import '../../../core/api/api_exception.dart';
import '../domain/catalogue_item.dart';
import 'catalogue_repository.dart';

/// Real API implementation of [CatalogueRepository] backed by /owner/offerings.
class ApiCatalogueRepository implements CatalogueRepository {
  ApiCatalogueRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<CatalogueItem>> getItems(int businessId) async {
    // The backend determines the business from the Bearer token, not businessId.
    try {
      final response = await _dio.get<List<dynamic>>('/owner/offerings');
      final data = response.data ?? const [];
      return data
          .map((item) => CatalogueItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDioException(
        error,
        fallbackMessage: 'Failed to load catalogue',
      );
    }
  }

  @override
  Future<CatalogueItem> addItem(CatalogueItem item) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/owner/offerings',
        data: item.toRequestJson(),
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException('Failed to add item');
      }
      return CatalogueItem.fromJson(data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(
        error,
        fallbackMessage: 'Failed to add item',
      );
    }
  }

  @override
  Future<CatalogueItem> updateItem(CatalogueItem item) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/owner/offerings/${item.id}',
        data: item.toRequestJson(),
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException('Failed to update item');
      }
      return CatalogueItem.fromJson(data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(
        error,
        fallbackMessage: 'Failed to update item',
      );
    }
  }

  @override
  Future<void> deleteItem(int id) async {
    try {
      await _dio.delete<void>('/owner/offerings/$id');
    } on DioException catch (error) {
      throw ApiException.fromDioException(
        error,
        fallbackMessage: 'Failed to delete item',
      );
    }
  }
}
