import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/catalogue/data/api_catalogue_repository.dart';
import '../features/catalogue/data/catalogue_repository.dart';
import '../features/search/data/api_search_repository.dart';
import '../features/search/data/search_repository.dart';
import 'api/api_client.dart';
import 'mock_database.dart';

// Single place to swap mock implementations for the real API later.

// Kept for tests and offline development.
final mockDatabaseProvider = Provider<MockDatabase>((ref) {
  return MockDatabase();
});

final catalogueRepositoryProvider = Provider<CatalogueRepository>((ref) {
  return ApiCatalogueRepository(ref.watch(dioProvider));
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return ApiSearchRepository(ref.watch(dioProvider));
});

/// Active business ID derived from the authenticated session.
final currentBusinessIdProvider = Provider<int?>((ref) {
  return ref.watch(authControllerProvider).value?.businessId;
});
