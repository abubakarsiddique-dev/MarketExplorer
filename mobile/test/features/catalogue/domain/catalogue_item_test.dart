import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/catalogue/domain/catalogue_item.dart';

void main() {
  group('CatalogueItem', () {
    test('fromJson handles string price and null description/image_url', () {
      final item = CatalogueItem.fromJson({
        'id': 10,
        'business_id': 42,
        'name': 'Espresso',
        'description': null,
        'price': '350.00',
        'image_url': null,
        'type': 'product',
      });

      expect(item.id, 10);
      expect(item.businessId, 42);
      expect(item.name, 'Espresso');
      expect(item.description, '');
      expect(item.price, 350.0);
      expect(item.imageUrl, isNull);
      expect(item.type, ItemType.product);
    });

    test('toRequestJson contains only name, type, price, description, image_url',
        () {
      const item = CatalogueItem(
        id: 10,
        businessId: 42,
        name: 'Haircut',
        description: '  Classic cut  ',
        price: 500.0,
        imageUrl: '  ',
        type: ItemType.service,
      );

      final json = item.toRequestJson();

      expect(
        json.keys.toSet(),
        {'name', 'type', 'price', 'description', 'image_url'},
      );
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('business_id'), isFalse);
      expect(json['name'], 'Haircut');
      expect(json['type'], 'service');
      expect(json['price'], 500.0);
      expect(json['description'], 'Classic cut');
      expect(json['image_url'], isNull);
    });
  });
}
