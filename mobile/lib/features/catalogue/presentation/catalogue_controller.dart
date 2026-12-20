import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/catalogue_item.dart';

/// Manages the current business's catalogue list and mutations.
class CatalogueController extends AsyncNotifier<List<CatalogueItem>> {
  @override
  Future<List<CatalogueItem>> build() async {
    final businessId = ref.watch(currentBusinessIdProvider);
    if (businessId == null) {
      throw Exception('This account is not linked to a business');
    }
    final repo = ref.watch(catalogueRepositoryProvider);
    return repo.getItems(businessId);
  }

  Future<void> add(CatalogueItem item) async {
    final repo = ref.read(catalogueRepositoryProvider);
    await repo.addItem(item);
    await _refresh();
  }

  Future<void> edit(CatalogueItem item) async {
    final repo = ref.read(catalogueRepositoryProvider);
    await repo.updateItem(item);
    await _refresh();
  }

  Future<void> remove(int id) async {
    final repo = ref.read(catalogueRepositoryProvider);
    await repo.deleteItem(id);
    await _refresh();
  }

  Future<void> _refresh() async {
    final businessId = ref.read(currentBusinessIdProvider);
    if (businessId == null) {
      throw Exception('This account is not linked to a business');
    }
    final repo = ref.read(catalogueRepositoryProvider);
    state = AsyncData(await repo.getItems(businessId));
  }
}

final catalogueControllerProvider =
    AsyncNotifierProvider<CatalogueController, List<CatalogueItem>>(
  CatalogueController.new,
  retry: (retryCount, error) => null,
);
