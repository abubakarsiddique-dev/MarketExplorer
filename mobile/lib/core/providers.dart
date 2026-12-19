import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/catalogue/data/catalogue_repository.dart';
import '../features/catalogue/data/mock_catalogue_repository.dart';
import '../features/search/data/mock_search_repository.dart';
import '../features/search/data/search_repository.dart';
import 'mock_database.dart';

// Single place to swap mock implementations for the real API later.

final mockDatabaseProvider = Provider<MockDatabase>((ref) {
  return MockDatabase();
});

final catalogueRepositoryProvider = Provider<CatalogueRepository>((ref) {
  return MockCatalogueRepository(ref.watch(mockDatabaseProvider));
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return MockSearchRepository(ref.watch(mockDatabaseProvider));
});

/// Temporary active business ID until authentication is wired up.
final currentBusinessIdProvider = Provider<int>((ref) => 1);
