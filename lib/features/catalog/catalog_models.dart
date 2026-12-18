enum ProductCategory {
  all('All'),
  electronics('Electronics'),
  workspace('Workspace'),
  lifestyle('Lifestyle'),
  fitness('Fitness');

  const ProductCategory(this.label);
  final String label;
}

class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.sku,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.priceInCents,
    required this.rating,
    required this.reviewCount,
    required this.badge,
    required this.accentColorValue,
  });

  final String id;
  final String sku;
  final String title;
  final String subtitle;
  final ProductCategory category;
  final int priceInCents;
  final double rating;
  final int reviewCount;
  final String badge;
  final int accentColorValue;

  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      'sku': sku,
      'title': title,
      'subtitle': subtitle,
      'category': category.name,
      'priceInCents': priceInCents,
      'rating': rating,
      'reviewCount': reviewCount,
      'badge': badge,
      'accentColorValue': accentColorValue,
    };
  }

  factory ShopProduct.fromFirestoreMap(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    final String catName = (map['category'] as String?) ?? 'electronics';
    final ProductCategory resolved = ProductCategory.values.firstWhere(
      (ProductCategory c) => c.name == catName,
      orElse: () => ProductCategory.electronics,
    );
    return ShopProduct(
      id: documentId,
      sku: map['sku'] as String,
      title: map['title'] as String,
      subtitle: (map['subtitle'] as String?) ?? '',
      category: resolved,
      priceInCents: map['priceInCents'] as int,
      rating: (map['rating'] as num).toDouble(),
      reviewCount: map['reviewCount'] as int,
      badge: (map['badge'] as String?) ?? 'Featured',
      accentColorValue: (map['accentColorValue'] as int?) ?? 0xFF6366F1,
    );
  }
}

class ShopFilterState {
  const ShopFilterState({
    this.category = ProductCategory.all,
    this.searchQuery = '',
    this.favoritesOnly = false,
    this.favoriteIds = const <String>{},
  });

  final ProductCategory category;
  final String searchQuery;
  final bool favoritesOnly;
  final Set<String> favoriteIds;

  ShopFilterState copyWith({
    ProductCategory? category,
    String? searchQuery,
    bool? favoritesOnly,
    Set<String>? favoriteIds,
  }) {
    return ShopFilterState(
      category: category ?? this.category,
      searchQuery: searchQuery ?? this.searchQuery,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }
}
