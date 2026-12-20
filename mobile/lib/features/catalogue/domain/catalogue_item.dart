enum ItemType { product, service }

class CatalogueItem {
  const CatalogueItem({
    this.id,
    required this.businessId,
    required this.name,
    this.description = '',
    required this.price,
    this.imageUrl,
    this.type = ItemType.product,
  });

  final int? id; // null until the backend creates the item
  final int businessId;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final ItemType type;

  CatalogueItem copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    ItemType? type,
  }) {
    return CatalogueItem(
      id: id ?? this.id,
      businessId: businessId, // an item never moves to another business
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
    );
  }

  factory CatalogueItem.fromJson(Map<String, dynamic> json) {
    return CatalogueItem(
      id: json['id'] as int?,
      businessId: json['business_id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: _parsePrice(json['price']),
      imageUrl: json['image_url'] as String?,
      type: ItemType.values.byName(json['type'] as String),
    );
  }

  Map<String, dynamic> toRequestJson() {
    final trimmedDescription = description.trim();
    final trimmedImageUrl = imageUrl?.trim() ?? '';
    return {
      'name': name,
      'type': type.name,
      'price': price,
      'description': trimmedDescription.isEmpty ? null : trimmedDescription,
      'image_url': trimmedImageUrl.isEmpty ? null : trimmedImageUrl,
    };
  }

  // The search endpoint sends price as a string ("350.00"). The catalogue
  // endpoints may do the same or send a number, so accept both.
  static double _parsePrice(Object? value) {
    if (value is num) return value.toDouble();
    return double.parse(value as String);
  }
}