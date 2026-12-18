import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/shop_theme.dart';
import 'core/utils/money_formatter.dart';
import 'features/cart/cart_engine.dart';
import 'features/cart/cart_tab.dart';
import 'features/catalog/discover_tab.dart';
import 'features/orders/order_models.dart';
import 'features/orders/orders_tab.dart';

void main() {
  runApp(const ProviderScope(child: ShopOrbitApp()));
}

class ShopOrbitApp extends StatelessWidget {
  const ShopOrbitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopOrbit',
      debugShowCheckedModeBanner: false,
      theme: buildShopOrbitTheme(),
      home: const ShopOrbitShell(),
    );
  }
}

class ShopOrbitShell extends ConsumerStatefulWidget {
  const ShopOrbitShell({super.key});

  @override
  ConsumerState<ShopOrbitShell> createState() => _ShopOrbitShellState();
}

class _ShopOrbitShellState extends ConsumerState<ShopOrbitShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final CartTotals cartTotals = ref.watch(cartProvider).totals;
    final int orderCount = ref.watch(ordersProvider).length;

    final List<Widget> pages = <Widget>[
      const DiscoverTab(),
      CartTab(onOrderPlaced: () => setState(() => _tabIndex = 2)),
      const OrdersTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Icon(Icons.shopping_bag_outlined, color: Color(0xFF818CF8)),
            SizedBox(width: 10),
            Text('ShopOrbit', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B31),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFF233055)),
                ),
                child: Text(
                  'Bag · ${formatUsdCents(cartTotals.totalCents)}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: pages[_tabIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (int idx) => setState(() => _tabIndex = idx),
        destinations: <Widget>[
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartTotals.totalUnits > 0,
              label: Text('${cartTotals.totalUnits}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$orderCount'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: const Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
