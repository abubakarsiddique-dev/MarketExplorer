import '../../../core/mock_database.dart';
import '../domain/search_result.dart';
import 'search_repository.dart';

/// In-memory implementation of [SearchRepository] that matches item names
/// case-insensitively and sorts results by price ascending.
class MockSearchRepository implements SearchRepository {
  MockSearchRepository(this._db);

  final MockDatabase _db;

  @override
  Future<List<SearchResult>> search(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return [];
    }

    final matches = _db.items
        .where((item) => item.name.toLowerCase().contains(normalized))
        .map((item) {
          final business = _db.businesses[item.businessId];
          return SearchResult(
            id: item.id!,
            businessId: item.businessId,
            name: item.name,
            businessName: business?.name ?? 'Unknown Business',
            type: item.type,
            price: item.price,
            businessRating: business?.rating,
          );
        })
        .toList()
      ..sort((a, b) => a.price.compareTo(b.price));

    return matches;
  }
}
