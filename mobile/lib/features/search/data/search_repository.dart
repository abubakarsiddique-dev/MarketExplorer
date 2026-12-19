import '../domain/search_result.dart';

/// Contract for searching offerings across all businesses.
abstract class SearchRepository {
  Future<List<SearchResult>> search(String query);
}
