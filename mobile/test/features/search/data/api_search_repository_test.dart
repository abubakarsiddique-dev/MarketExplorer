import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/catalogue/domain/catalogue_item.dart';
import 'package:mobile/features/search/data/api_search_repository.dart';

import '../../../helpers/fake_http_client_adapter.dart';

void main() {
  Dio createDio(FakeHttpClientAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = adapter;
    return dio;
  }

  group('ApiSearchRepository', () {
    test('empty or whitespace query returns [] without any HTTP call',
        () async {
      final adapter = FakeHttpClientAdapter((_) {
        fail('HTTP request should not be made for empty query');
      });
      final repo = ApiSearchRepository(createDio(adapter));

      expect(await repo.search(''), isEmpty);
      expect(await repo.search('   \t\n '), isEmpty);
      expect(adapter.requests, isEmpty);
    });

    test('normal query sends q as query parameter and parses 200 list',
        () async {
      final adapter = FakeHttpClientAdapter((options) {
        expect(options.method, 'GET');
        expect(options.path, '/offerings/search');
        expect(options.queryParameters, {'q': 'coffee'});
        return jsonResponse([
          {
            'id': 3,
            'business_id': 11,
            'name': 'Iced Coffee',
            'business_name': 'Roasters',
            'type': 'product',
            'price': '350.00',
            'business_rating': 4.8,
          },
        ]);
      });

      final repo = ApiSearchRepository(createDio(adapter));
      final results = await repo.search('  coffee  ');

      expect(adapter.requests, hasLength(1));
      expect(results, hasLength(1));
      expect(results.first.id, 3);
      expect(results.first.name, 'Iced Coffee');
      expect(results.first.type, ItemType.product);
      expect(results.first.price, 350.0);
      expect(results.first.businessRating, 4.8);
    });
  });
}
