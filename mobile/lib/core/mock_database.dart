import '../features/catalogue/domain/catalogue_item.dart';

/// Lightweight business metadata used by the mock search repository.
class MockBusiness {
  const MockBusiness({required this.name, this.rating});

  final String name;
  final double? rating; // null when the business has no reviews yet
}

/// In-memory store shared by the mock repositories so catalogue edits
/// immediately show up in search results.
class MockDatabase {
  int _nextId = 10;

  final Map<int, MockBusiness> businesses = {
    1: const MockBusiness(name: 'Burger Barn', rating: 4.6),
    2: const MockBusiness(name: 'Spice & Grill', rating: 4.2),
    3: const MockBusiness(name: 'Street Bites', rating: null),
    4: const MockBusiness(name: 'QuickFix Studio', rating: 4.8),
  };

  final List<CatalogueItem> items = [
    const CatalogueItem(
      id: 1,
      businessId: 1,
      name: 'Chicken Burger',
      description: 'Crispy chicken fillet with house sauce',
      price: 450,
    ),
    const CatalogueItem(
      id: 2,
      businessId: 1,
      name: 'Loaded Fries',
      description: 'Seasoned fries with cheddar and jalapenos',
      price: 280,
    ),
    const CatalogueItem(
      id: 3,
      businessId: 2,
      name: 'Chicken Burger',
      description: 'Grilled spiced chicken patty on brioche',
      price: 390,
    ),
    const CatalogueItem(
      id: 4,
      businessId: 2,
      name: 'Mint Lemonade',
      description: 'Freshly squeezed lemon with crushed mint',
      price: 150,
    ),
    const CatalogueItem(
      id: 5,
      businessId: 3,
      name: 'Chicken Burger',
      description: 'Classic street-style chicken burger',
      price: 320,
    ),
    const CatalogueItem(
      id: 6,
      businessId: 3,
      name: 'Club Sandwich',
      description: 'Triple-decker toasted chicken sandwich',
      price: 360,
    ),
    const CatalogueItem(
      id: 7,
      businessId: 3,
      name: 'Cold Coffee',
      description: 'Chilled espresso with milk',
      price: 220,
    ),
    const CatalogueItem(
      id: 8,
      businessId: 4,
      name: 'Phone Screen Repair',
      description: 'Same-day display replacement',
      price: 3500,
      type: ItemType.service,
    ),
    const CatalogueItem(
      id: 9,
      businessId: 4,
      name: 'Laptop Cleanup',
      description: 'Dust removal and thermal paste service',
      price: 1200,
      type: ItemType.service,
    ),
  ];

  int allocateId() => _nextId++;
}
