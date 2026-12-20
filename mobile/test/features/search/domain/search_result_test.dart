import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/catalogue/domain/catalogue_item.dart';
import 'package:mobile/features/search/domain/search_result.dart';

void main() {
  group('SearchResult.fromJson', () {
    test('parses string price and null business_rating', () {
      final result = SearchResult.fromJson({
        'id': 1,
        'business_id': 7,
        'name': 'Latte',
        'business_name': 'Beanery',
        'type': 'product',
        'price': '350.00',
        'business_rating': null,
      });

      expect(result.id, 1);
      expect(result.businessId, 7);
      expect(result.name, 'Latte');
      expect(result.businessName, 'Beanery');
      expect(result.type, ItemType.product);
      expect(result.price, 350.0);
      expect(result.businessRating, isNull);
    });

    test('parses non-null business_rating', () {
      final result = SearchResult.fromJson({
        'id': 2,
        'business_id': 8,
        'name': 'Massage',
        'business_name': 'Spa',
        'type': 'service',
        'price': '1200.50',
        'business_rating': 4.5,
      });

      expect(result.type, ItemType.service);
      expect(result.price, 1200.5);
      expect(result.businessRating, 4.5);
    });
  });
}
