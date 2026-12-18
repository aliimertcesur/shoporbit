import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/shop_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../orders/order_models.dart';
import 'cart_engine.dart';

class CartTab extends ConsumerWidget {
  const CartTab({super.key, required this.onOrderPlaced});

  final VoidCallback onOrderPlaced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CartState cart = ref.watch(cartProvider);
    final CartTotals totals = cart.totals;
    final double shipProgress = totals.subtotalCents == 0
        ? 0.0
        : ((kFreeShippingThresholdCents - totals.freeShippingRemainingCents) /
                kFreeShippingThresholdCents)
            .clamp(0.0, 1.0);

    if (cart.items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Your cart is empty. Add products from Discover to test promo codes & instant checkout.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        OrbitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(Icons.local_shipping_outlined,
                      color: Color(0xFF10B981), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      totals.freeShippingRemainingCents == 0
                          ? 'FREE Express Shipping applied!'
                          : '${formatUsdCents(totals.freeShippingRemainingCents)} away from FREE Express Shipping',
                      style:
                          const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: shipProgress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF0B1020),
                  color: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...cart.items.map((CartItem item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OrbitCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(item.product.title,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(
                          '${formatUsdCents(item.product.priceInCents)} each · Line: ${formatUsdCents(item.lineTotalCents)}',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => ref
                        .read(cartProvider.notifier)
                        .decrementProduct(item.product.id),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${item.quantity}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  IconButton(
                    onPressed: () =>
                        ref.read(cartProvider.notifier).addProduct(item.product),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        OrbitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Promo Discounts',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  ActionChip(
                    key: const ValueKey<String>('promo-save15'),
                    label: const Text('Apply SAVE15 (15% off)'),
                    onPressed: () =>
                        ref.read(cartProvider.notifier).applyPromoCode('SAVE15'),
                  ),
                  ActionChip(
                    key: const ValueKey<String>('promo-orbit20'),
                    label: const Text('Apply ORBIT20 (20% off \$100+)'),
                    onPressed: () =>
                        ref.read(cartProvider.notifier).applyPromoCode('ORBIT20'),
                  ),
                ],
              ),
              if (cart.promoMessage != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  cart.promoMessage!,
                  style: const TextStyle(fontSize: 12, color: Color(0xFFA5B4FC)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        OrbitCard(
          child: Column(
            children: <Widget>[
              _SummaryRow(
                label: 'Subtotal (${totals.totalUnits} items)',
                value: formatUsdCents(totals.subtotalCents),
              ),
              const SizedBox(height: 6),
              _SummaryRow(
                label: 'Promo Discount',
                value: totals.discountCents > 0
                    ? '-${formatUsdCents(totals.discountCents)}'
                    : '\$0.00',
                valueColor: const Color(0xFF10B981),
              ),
              const SizedBox(height: 6),
              _SummaryRow(
                label: 'Express Shipping',
                value: totals.shippingCents == 0
                    ? 'FREE'
                    : formatUsdCents(totals.shippingCents),
              ),
              const Divider(height: 20, color: Color(0xFF233055)),
              _SummaryRow(
                label: 'Order Total',
                value: formatUsdCents(totals.totalCents),
                bold: true,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey<String>('place-order-btn'),
                  onPressed: () {
                    final ShopOrder? created =
                        ref.read(ordersProvider.notifier).checkoutCurrentCart();
                    if (created != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Order ${created.orderId} confirmed!')),
                      );
                      onOrderPlaced();
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text('Place Order · ${formatUsdCents(totals.totalCents)}'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 16 : 13,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: style),
        Text(value, style: style.copyWith(color: valueColor)),
      ],
    );
  }
}
