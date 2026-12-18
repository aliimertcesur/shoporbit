import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoporbit/main.dart';

void main() {
  testWidgets('Storefront browse, SAVE15 cart promo, and instant checkout flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: ShopOrbitApp()));
    expect(find.text('ShopOrbit'), findsOneWidget);
    expect(find.text('AeroPulse ANC Wireless Headphones'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('add-prod-anc-01')));
    await tester.pump();

    await tester.tap(find.text('Cart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey<String>('promo-save15')));
    await tester.pump();
    expect(find.text('-\$19.35'), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('place-order-btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ORD-2026-843'), findsOneWidget);
  });
}
