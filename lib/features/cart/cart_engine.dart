import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../catalog/catalog_models.dart';

const int kFreeShippingThresholdCents = 10000;
const int kStandardShippingCents = 799;

class CartItem {
  const CartItem({required this.product, required this.quantity});
  final ShopProduct product;
  final int quantity;
  int get lineTotalCents => product.priceInCents * quantity;
}

class CartTotals {
  const CartTotals({
    required this.totalUnits,
    required this.subtotalCents,
    required this.discountCents,
    required this.shippingCents,
    required this.freeShippingRemainingCents,
    required this.totalCents,
  });

  final int totalUnits;
  final int subtotalCents;
  final int discountCents;
  final int shippingCents;
  final int freeShippingRemainingCents;
  final int totalCents;
}

class CartState {
  const CartState({
    this.items = const <CartItem>[],
    this.appliedPromo,
    this.promoMessage,
  });

  final List<CartItem> items;
  final String? appliedPromo;
  final String? promoMessage;

  CartTotals get totals {
    final int units = items.fold<int>(0, (int s, CartItem i) => s + i.quantity);
    final int sub = items.fold<int>(0, (int s, CartItem i) => s + i.lineTotalCents);
    if (sub == 0) {
      return const CartTotals(
        totalUnits: 0,
        subtotalCents: 0,
        discountCents: 0,
        shippingCents: 0,
        freeShippingRemainingCents: kFreeShippingThresholdCents,
        totalCents: 0,
      );
    }
    int disc = 0;
    if (appliedPromo == 'SAVE15') {
      disc = (sub * 15) ~/ 100;
    } else if (appliedPromo == 'ORBIT20' && sub >= 10000) {
      disc = (sub * 20) ~/ 100;
    }
    final int net = sub - disc;
    final int ship = net >= kFreeShippingThresholdCents ? 0 : kStandardShippingCents;
    final int rem = net >= kFreeShippingThresholdCents
        ? 0
        : (kFreeShippingThresholdCents - net);
    return CartTotals(
      totalUnits: units,
      subtotalCents: sub,
      discountCents: disc,
      shippingCents: ship,
      freeShippingRemainingCents: rem,
      totalCents: net + ship,
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  void addProduct(ShopProduct product) {
    final List<CartItem> next = <CartItem>[];
    bool found = false;
    for (final CartItem item in state.items) {
      if (item.product.id == product.id) {
        next.add(CartItem(product: product, quantity: item.quantity + 1));
        found = true;
      } else {
        next.add(item);
      }
    }
    if (!found) {
      next.add(CartItem(product: product, quantity: 1));
    }
    state = CartState(
      items: next,
      appliedPromo: state.appliedPromo,
      promoMessage: state.promoMessage,
    );
  }

  void decrementProduct(String productId) {
    final List<CartItem> next = <CartItem>[];
    for (final CartItem item in state.items) {
      if (item.product.id == productId) {
        if (item.quantity > 1) {
          next.add(CartItem(product: item.product, quantity: item.quantity - 1));
        }
      } else {
        next.add(item);
      }
    }
    state = CartState(
      items: next,
      appliedPromo: state.appliedPromo,
      promoMessage: state.promoMessage,
    );
  }

  void applyPromoCode(String rawCode) {
    final String code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      state = CartState(items: state.items);
    } else if (code == 'SAVE15') {
      state = CartState(
        items: state.items,
        appliedPromo: 'SAVE15',
        promoMessage: 'SAVE15 applied (15% off)',
      );
    } else if (code == 'ORBIT20') {
      if (state.totals.subtotalCents < 10000) {
        state = CartState(
          items: state.items,
          promoMessage: 'ORBIT20 requires \$100.00+ subtotal',
        );
      } else {
        state = CartState(
          items: state.items,
          appliedPromo: 'ORBIT20',
          promoMessage: 'ORBIT20 applied (20% VIP discount)',
        );
      }
    } else {
      state = CartState(
        items: state.items,
        promoMessage: 'Invalid promo code (try SAVE15 or ORBIT20)',
      );
    }
  }

  void clearCart() => state = const CartState();
}

final NotifierProvider<CartNotifier, CartState> cartProvider =
    NotifierProvider<CartNotifier, CartState>(CartNotifier.new);
