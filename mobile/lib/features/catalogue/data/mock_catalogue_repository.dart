import '../../../core/mock_database.dart';
import '../domain/catalogue_item.dart';
import 'catalogue_repository.dart';

/// In-memory implementation of [CatalogueRepository] with a short delay
/// to mimic network latency during development.
class MockCatalogueRepository implements CatalogueRepository {
  MockCatalogueRepository(this._db);

  final MockDatabase _db;

  static const _delay = Duration(milliseconds: 300);

  @override
  Future<List<CatalogueItem>> getItems(int businessId) async {
    await Future.delayed(_delay);
    return _db.items.where((item) => item.businessId == businessId).toList();
  }

  @override
  Future<CatalogueItem> addItem(CatalogueItem item) async {
    await Future.delayed(_delay);
    final created = item.copyWith(id: item.id ?? _db.allocateId());
    _db.items.add(created);
    return created;
  }

  @override
  Future<CatalogueItem> updateItem(CatalogueItem item) async {
    await Future.delayed(_delay);
    final index = _db.items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) {
      throw StateError('CatalogueItem with id ${item.id} not found');
    }
    _db.items[index] = item;
    return item;
  }

  @override
  Future<void> deleteItem(int id) async {
    await Future.delayed(_delay);
    _db.items.removeWhere((item) => item.id == id);
  }
}
