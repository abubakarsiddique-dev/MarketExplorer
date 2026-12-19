import '../../catalogue/domain/catalogue_item.dart';

/// One row returned by GET /offerings/search. It is flat on purpose: it
/// mirrors exactly what the API returns, so it is a separate model from
/// CatalogueItem.
class SearchResult {
  const SearchResult({
    required this.id,
    required this.businessId,
    required this.name,
    required this.businessName,
    required this.type,
    required this.price,
    this.businessRating,
  });

  final int id;
  final int businessId;
  final String name;
  final String businessName;
  final ItemType type;
  final double price;
  final double? businessRating; // null when the business has no reviews yet

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      id: json['id'] as int,
      businessId: json['business_id'] as int,
      name: json['name'] as String,
      businessName: json['business_name'] as String,
      type: ItemType.values.byName(json['type'] as String),
      price: double.parse(json['price'] as String), // API sends "350.00"
      businessRating: (json['business_rating'] as num?)?.toDouble(),
    );
  }
}