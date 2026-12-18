import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'catalog_models.dart';

const List<ShopProduct> kSeedCatalog = <ShopProduct>[
  ShopProduct(
    id: 'prod-anc-01',
    sku: 'ORB-AUDIO-01',
    title: 'AeroPulse ANC Wireless Headphones',
    subtitle: 'Hybrid 45dB noise cancellation · 40h USB-C battery',
    category: ProductCategory.electronics,
    priceInCents: 12900,
    rating: 4.9,
    reviewCount: 342,
    badge: 'Best Seller',
    accentColorValue: 0xFF6366F1,
  ),
  ShopProduct(
    id: 'prod-kbd-02',
    sku: 'ORB-DESK-02',
    title: 'KeyCraft 75% Mechanical Keyboard',
    subtitle: 'Gasket aluminum frame · Tri-mode wireless',
    category: ProductCategory.workspace,
    priceInCents: 8950,
    rating: 4.8,
    reviewCount: 218,
    badge: 'New Arrival',
    accentColorValue: 0xFF0EA5E9,
  ),
  ShopProduct(
    id: 'prod-stand-03',
    sku: 'ORB-DESK-03',
    title: 'AlloyLift Ergonomic MacBook Riser',
    subtitle: 'CNC anodized aluminum · 6-angle elevation',
    category: ProductCategory.workspace,
    priceInCents: 3800,
    rating: 4.7,
    reviewCount: 164,
    badge: 'Ergonomic',
    accentColorValue: 0xFF10B981,
  ),
  ShopProduct(
    id: 'prod-lamp-04',
    sku: 'ORB-ELEC-04',
    title: 'LumaBar Monitor Light Bar',
    subtitle: 'Zero-glare CRI 97+ beam · Touch dimmer',
    category: ProductCategory.electronics,
    priceInCents: 5400,
    rating: 4.8,
    reviewCount: 129,
    badge: 'Top Rated',
    accentColorValue: 0xFFF59E0B,
  ),
  ShopProduct(
    id: 'prod-mug-05',
    sku: 'ORB-LIFE-05',
    title: 'ThermoCore Travel Tumbler 500ml',
    subtitle: '12h hot / 24h cold · Ceramic leakproof lid',
    category: ProductCategory.lifestyle,
    priceInCents: 3200,
    rating: 4.9,
    reviewCount: 410,
    badge: 'Eco Pick',
    accentColorValue: 0xFFEC4899,
  ),
  ShopProduct(
    id: 'prod-mat-06',
    sku: 'ORB-FIT-06',
    title: 'GripFlow 8mm Studio Yoga Mat',
    subtitle: 'Laser posture markers · Dual-layer TPE',
    category: ProductCategory.fitness,
    priceInCents: 4600,
    rating: 4.7,
    reviewCount: 95,
    badge: 'Studio',
    accentColorValue: 0xFF8B5CF6,
  ),
];

abstract class CatalogRepository {
  List<ShopProduct> fetchProducts();
  List<Map<String, dynamic>> exportFirestoreCollection();
}

class FirestoreReadyCatalogRepository implements CatalogRepository {
  const FirestoreReadyCatalogRepository();

  @override
  List<ShopProduct> fetchProducts() => kSeedCatalog;

  @override
  List<Map<String, dynamic>> exportFirestoreCollection() {
    return kSeedCatalog
        .map((ShopProduct p) => <String, dynamic>{'id': p.id, ...p.toFirestoreMap()})
        .toList();
  }
}

class ShopFilterNotifier extends Notifier<ShopFilterState> {
  @override
  ShopFilterState build() => const ShopFilterState();

  void setCategory(ProductCategory c) => state = state.copyWith(category: c);
  void setSearchQuery(String q) => state = state.copyWith(searchQuery: q);
  void toggleFavoritesOnly() =>
      state = state.copyWith(favoritesOnly: !state.favoritesOnly);

  void toggleFavorite(String id) {
    final Set<String> next = Set<String>.from(state.favoriteIds);
    if (!next.remove(id)) {
      next.add(id);
    }
    state = state.copyWith(favoriteIds: next);
  }
}

final Provider<CatalogRepository> catalogRepositoryProvider =
    Provider<CatalogRepository>((ref) => const FirestoreReadyCatalogRepository());

final NotifierProvider<ShopFilterNotifier, ShopFilterState> shopFilterProvider =
    NotifierProvider<ShopFilterNotifier, ShopFilterState>(ShopFilterNotifier.new);

final Provider<List<ShopProduct>> filteredCatalogProvider =
    Provider<List<ShopProduct>>((ref) {
  final List<ShopProduct> all = ref.watch(catalogRepositoryProvider).fetchProducts();
  final ShopFilterState f = ref.watch(shopFilterProvider);
  final String q = f.searchQuery.trim().toLowerCase();
  return all.where((ShopProduct p) {
    if (f.category != ProductCategory.all && p.category != f.category) {
      return false;
    }
    if (f.favoritesOnly && !f.favoriteIds.contains(p.id)) {
      return false;
    }
    if (q.isNotEmpty &&
        !p.title.toLowerCase().contains(q) &&
        !p.subtitle.toLowerCase().contains(q) &&
        !p.sku.toLowerCase().contains(q)) {
      return false;
    }
    return true;
  }).toList();
});
