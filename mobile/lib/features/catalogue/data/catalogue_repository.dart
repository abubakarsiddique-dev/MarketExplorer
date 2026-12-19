import '../domain/catalogue_item.dart';

/// Contract for reading and mutating a business's catalogue.
abstract class CatalogueRepository {
  Future<List<CatalogueItem>> getItems(int businessId);
  Future<CatalogueItem> addItem(CatalogueItem item);
  Future<CatalogueItem> updateItem(CatalogueItem item);
  Future<void> deleteItem(int id);
}
