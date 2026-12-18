import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/shop_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../cart/cart_engine.dart';
import 'catalog_models.dart';
import 'catalog_repository.dart';

class DiscoverTab extends ConsumerWidget {
  const DiscoverTab({super.key});

  IconData _iconFor(ProductCategory cat) {
    switch (cat) {
      case ProductCategory.electronics:
        return Icons.headphones;
      case ProductCategory.workspace:
        return Icons.keyboard;
      case ProductCategory.lifestyle:
        return Icons.local_cafe;
      case ProductCategory.fitness:
        return Icons.fitness_center;
      case ProductCategory.all:
        return Icons.auto_awesome;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ShopFilterState filter = ref.watch(shopFilterProvider);
    final List<ShopProduct> products = ref.watch(filteredCatalogProvider);
    final CartState cart = ref.watch(cartProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF312E81), Color(0xFF1E1B4B)],
            ),
            border: Border.all(color: const Color(0xFF4F46E5)),
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.local_offer_outlined, color: Color(0xFFA5B4FC)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  cart.totals.freeShippingRemainingCents == 0
                      ? 'FREE Express Shipping unlocked! Apply SAVE15 or ORBIT20 in Cart.'
                      : 'Add ${formatUsdCents(cart.totals.freeShippingRemainingCents)} more for FREE Express Shipping · Code SAVE15 (15% off)',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                onChanged: (String v) =>
                    ref.read(shopFilterProvider.notifier).setSearchQuery(v),
                decoration: InputDecoration(
                  hintText: 'Search products, SKU, or features...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFF131B31),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF233055)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilterChip(
              label: const Text('Saved'),
              avatar: Icon(
                filter.favoritesOnly ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: const Color(0xFFEC4899),
              ),
              selected: filter.favoritesOnly,
              onSelected: (_) =>
                  ref.read(shopFilterProvider.notifier).toggleFavoritesOnly(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ProductCategory.values.map((ProductCategory cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat.label),
                  selected: filter.category == cat,
                  onSelected: (_) =>
                      ref.read(shopFilterProvider.notifier).setCategory(cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('No matching products found.')),
          )
        else
          ...products.map((ShopProduct p) {
            final bool isFav = filter.favoriteIds.contains(p.id);
            final int qty = cart.items
                .where((CartItem i) => i.product.id == p.id)
                .fold<int>(0, (int s, CartItem i) => s + i.quantity);
            final Color accent = Color(p.accentColorValue);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrbitCard(
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: accent.withValues(alpha: 0.5)),
                      ),
                      child: Icon(_iconFor(p.category), color: accent, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  p.badge,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '★ ${p.rating} (${p.reviewCount})',
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFFFBBF24)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.subtitle,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatUsdCents(p.priceInCents),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: <Widget>[
                        IconButton(
                          onPressed: () =>
                              ref.read(shopFilterProvider.notifier).toggleFavorite(p.id),
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav
                                ? const Color(0xFFEC4899)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          key: ValueKey<String>('add-${p.id}'),
                          onPressed: () =>
                              ref.read(cartProvider.notifier).addProduct(p),
                          icon: const Icon(Icons.add_shopping_cart, size: 16),
                          label: Text(qty > 0 ? 'Add ($qty)' : 'Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
