import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoporbit/core/utils/money_formatter.dart';
import 'package:shoporbit/features/cart/cart_engine.dart';
import 'package:shoporbit/features/catalog/catalog_models.dart';
import 'package:shoporbit/features/catalog/catalog_repository.dart';
import 'package:shoporbit/features/orders/order_models.dart';

void main() {
  test('formatUsdCents formats minor units accurately', () {
    expect(formatUsdCents(12900), '\$129.00');
    expect(formatUsdCents(799), '\$7.99');
  });

  test('Firestore document round-trip preserves product schema', () {
    final ShopProduct p = kSeedCatalog.first;
    final ShopProduct hydrated =
        ShopProduct.fromFirestoreMap(p.toFirestoreMap(), documentId: p.id);
    expect(hydrated.sku, p.sku);
    expect(hydrated.priceInCents, p.priceInCents);
  });

  test('Catalog filter combines category and search query', () {
    final ProviderContainer c = ProviderContainer();
    addTearDown(c.dispose);
    c.read(shopFilterProvider.notifier).setCategory(ProductCategory.workspace);
    expect(c.read(filteredCatalogProvider).length, 2);
    c.read(shopFilterProvider.notifier).setSearchQuery('keyboard');
    expect(c.read(filteredCatalogProvider).single.sku, 'ORB-DESK-02');
  });

  test('Cart SAVE15 promo, free shipping, and checkout pipeline', () {
    final ProviderContainer c = ProviderContainer();
    addTearDown(c.dispose);
    c.read(cartProvider.notifier).addProduct(kSeedCatalog[4]);
    expect(c.read(cartProvider).totals.shippingCents, 799);

    c.read(cartProvider.notifier).addProduct(kSeedCatalog[0]);
    c.read(cartProvider.notifier).applyPromoCode('save15');
    final CartTotals t = c.read(cartProvider).totals;
    expect(t.subtotalCents, 16100);
    expect(t.discountCents, 2415);
    expect(t.shippingCents, 0);
    expect(t.totalCents, 13685);

    final ShopOrder? created = c.read(ordersProvider.notifier).checkoutCurrentCart();
    expect(created?.totalCents, 13685);
    expect(c.read(cartProvider).items, isEmpty);
    expect(c.read(ordersProvider).length, 2);
  });
}
