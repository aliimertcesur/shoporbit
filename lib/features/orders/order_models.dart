import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cart/cart_engine.dart';

class ShopOrder {
  const ShopOrder({
    required this.orderId,
    required this.dateLabel,
    required this.itemCount,
    required this.totalCents,
    required this.discountCents,
    required this.shippingCents,
    required this.status,
    required this.summaryLines,
    this.promoCode,
  });

  final String orderId;
  final String dateLabel;
  final int itemCount;
  final int totalCents;
  final int discountCents;
  final int shippingCents;
  final String status;
  final List<String> summaryLines;
  final String? promoCode;

  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      'orderId': orderId,
      'dateLabel': dateLabel,
      'itemCount': itemCount,
      'totalCents': totalCents,
      'discountCents': discountCents,
      'shippingCents': shippingCents,
      'status': status,
      'summaryLines': summaryLines,
      'promoCode': promoCode,
    };
  }
}

const List<ShopOrder> _kSeedOrders = <ShopOrder>[
  ShopOrder(
    orderId: 'ORD-2026-841',
    dateLabel: '2026-12-14',
    itemCount: 2,
    totalCents: 10370,
    discountCents: 1830,
    shippingCents: 0,
    status: 'Delivered',
    promoCode: 'SAVE15',
    summaryLines: <String>[
      '1x KeyCraft 75% Mechanical Keyboard',
      '1x ThermoCore Travel Tumbler 500ml',
    ],
  ),
];

class OrdersNotifier extends Notifier<List<ShopOrder>> {
  @override
  List<ShopOrder> build() => _kSeedOrders;

  ShopOrder? checkoutCurrentCart() {
    final CartState cart = ref.read(cartProvider);
    if (cart.items.isEmpty) {
      return null;
    }
    final CartTotals t = cart.totals;
    final ShopOrder order = ShopOrder(
      orderId: 'ORD-2026-${842 + state.length}',
      dateLabel: 'Just now',
      itemCount: t.totalUnits,
      totalCents: t.totalCents,
      discountCents: t.discountCents,
      shippingCents: t.shippingCents,
      status: 'Confirmed · Firestore Sync Ready',
      promoCode: cart.appliedPromo,
      summaryLines: cart.items
          .map((CartItem i) => '${i.quantity}x ${i.product.title}')
          .toList(),
    );
    state = <ShopOrder>[order, ...state];
    ref.read(cartProvider.notifier).clearCart();
    return order;
  }
}

final NotifierProvider<OrdersNotifier, List<ShopOrder>> ordersProvider =
    NotifierProvider<OrdersNotifier, List<ShopOrder>>(OrdersNotifier.new);
