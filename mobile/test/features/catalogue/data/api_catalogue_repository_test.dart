import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_exception.dart';
import 'package:mobile/features/catalogue/data/api_catalogue_repository.dart';
import 'package:mobile/features/catalogue/domain/catalogue_item.dart';

import '../../../helpers/fake_http_client_adapter.dart';

void main() {
  Dio createDio(FakeHttpClientAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = adapter;
    return dio;
  }

  group('ApiCatalogueRepository', () {
    test('getItems parses a list of CatalogueItem', () async {
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.method, 'GET');
        expect(options.path, '/owner/offerings');
        return jsonResponse([
          {
            'id': 1,
            'business_id': 5,
            'name': 'Coffee',
            'description': null,
            'price': '250.00',
            'image_url': null,
            'type': 'product',
          },
        ]);
      });

      final repo = ApiCatalogueRepository(createDio(adapter));
      final items = await repo.getItems(5);

      expect(items, hasLength(1));
      expect(items.first.id, 1);
      expect(items.first.name, 'Coffee');
      expect(items.first.price, 250.0);
    });

    test('addItem sends request body and parses 201 response', () async {
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.method, 'POST');
        expect(options.path, '/owner/offerings');
        expect(options.data, {
          'name': 'Tea',
          'type': 'product',
          'price': 120.0,
          'description': 'Green tea',
          'image_url': null,
        });
        return jsonResponse(
          {
            'id': 9,
            'business_id': 5,
            'name': 'Tea',
            'description': 'Green tea',
            'price': '120.00',
            'image_url': null,
            'type': 'product',
          },
          statusCode: 201,
        );
      });

      final repo = ApiCatalogueRepository(createDio(adapter));
      final created = await repo.addItem(
        const CatalogueItem(
          businessId: 5,
          name: 'Tea',
          description: 'Green tea',
          price: 120.0,
          type: ItemType.product,
        ),
      );

      expect(created.id, 9);
      expect(created.name, 'Tea');
      expect(created.price, 120.0);
    });

    test('deleteItem handles 204 with empty body', () async {
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.method, 'DELETE');
        expect(options.path, '/owner/offerings/9');
        return emptyResponse(statusCode: 204);
      });

      final repo = ApiCatalogueRepository(createDio(adapter));
      await expectLater(repo.deleteItem(9), completes);
    });

    test('422 response throws ApiException', () async {
      final adapter = FakeHttpClientAdapter((_) {
        return jsonResponse(
          {
            'detail': [
              {
                'loc': ['body', 'price'],
                'msg': 'Input should be greater than 0',
                'type': 'greater_than',
              },
            ],
          },
          statusCode: 422,
        );
      });

      final repo = ApiCatalogueRepository(createDio(adapter));

      await expectLater(
        () => repo.getItems(5),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having(
                (e) => e.message,
                'message',
                'Input should be greater than 0',
              ),
        ),
      );
    });
  });
}
