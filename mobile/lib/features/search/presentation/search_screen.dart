import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/price_formatter.dart';
import '../../../core/providers.dart';
import '../../catalogue/domain/catalogue_item.dart';
import '../domain/search_result.dart';

enum _SearchTypeFilter { all, products, services }

/// Search tab where users look up items/services across nearby businesses.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();

  AsyncValue<List<SearchResult>>? _resultsState;
  int _latestRequestId = 0;
  _SearchTypeFilter _typeFilter = _SearchTypeFilter.all;

  void _clearSearch() {
    _queryController.clear();
    _latestRequestId++;
    setState(() {
      _resultsState = null;
      _typeFilter = _SearchTypeFilter.all;
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) {
      setState(() => _resultsState = null);
      return;
    }

    final requestId = ++_latestRequestId;
    setState(() => _resultsState = const AsyncLoading());

    try {
      final results = await ref.read(searchRepositoryProvider).search(query);
      if (!mounted || requestId != _latestRequestId) return;
      setState(() => _resultsState = AsyncData(results));
    } catch (error, stackTrace) {
      if (!mounted || requestId != _latestRequestId) return;
      setState(() => _resultsState = AsyncError(error, stackTrace));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MarketExplorer',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Search first, travel second.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _queryController,
                    builder: (context, value, _) {
                      return TextField(
                        controller: _queryController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _runSearch(),
                        decoration: InputDecoration(
                          hintText: 'Search products or services...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: value.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  tooltip: 'Clear',
                                  onPressed: _clearSearch,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _runSearch,
                  child: const Text('Search'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final state = _resultsState;
    if (state == null) {
      return const Center(
        child: Text('Enter an item name to compare prices across businesses.'),
      );
    }

    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Search failed: $error',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _runSearch,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (results) {
        if (results.isEmpty) {
          return const Center(
            child: Text('No businesses offer this'),
          );
        }

        final filteredResults = switch (_typeFilter) {
          _SearchTypeFilter.all => results,
          _SearchTypeFilter.products =>
            results.where((item) => item.type == ItemType.product).toList(),
          _SearchTypeFilter.services =>
            results.where((item) => item.type == ItemType.service).toList(),
        };

        double? minPrice;
        var showCheapestBadge = false;
        if (filteredResults.length >= 2) {
          var low = filteredResults.first.price;
          var high = filteredResults.first.price;
          for (final item in filteredResults.skip(1)) {
            if (item.price < low) low = item.price;
            if (item.price > high) high = item.price;
          }
          if (low < high) {
            minPrice = low;
            showCheapestBadge = true;
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _typeFilter == _SearchTypeFilter.all,
                  onSelected: (_) =>
                      setState(() => _typeFilter = _SearchTypeFilter.all),
                ),
                ChoiceChip(
                  label: const Text('Products'),
                  selected: _typeFilter == _SearchTypeFilter.products,
                  onSelected: (_) =>
                      setState(() => _typeFilter = _SearchTypeFilter.products),
                ),
                ChoiceChip(
                  label: const Text('Services'),
                  selected: _typeFilter == _SearchTypeFilter.services,
                  onSelected: (_) =>
                      setState(() => _typeFilter = _SearchTypeFilter.services),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: filteredResults.isEmpty
                  ? Center(
                      child: Text(
                        _typeFilter == _SearchTypeFilter.products
                            ? 'No products match'
                            : 'No services match',
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredResults.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = filteredResults[index];
                        final isCheapest =
                            showCheapestBadge && item.price == minPrice;
                        final theme = Theme.of(context);
                        final isProduct = item.type == ItemType.product;

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: theme.colorScheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isProduct
                                            ? theme.colorScheme.primaryContainer
                                            : theme
                                                .colorScheme.secondaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        isProduct ? 'Product' : 'Service',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: isProduct
                                              ? theme.colorScheme
                                                  .onPrimaryContainer
                                              : theme.colorScheme
                                                  .onSecondaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (isCheapest) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme.tertiaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Cheapest',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: theme.colorScheme
                                                .onTertiaryContainer,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.businessName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      formatPrice(item.price),
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    _RatingView(rating: item.businessRating),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _RatingView extends StatelessWidget {
  const _RatingView({required this.rating});

  final double? rating;

  @override
  Widget build(BuildContext context) {
    if (rating == null) {
      return Text(
        'No reviews yet',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }

    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(rating!.toStringAsFixed(1)),
      ],
    );
  }
}
