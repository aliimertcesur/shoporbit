import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/shop_theme.dart';
import '../../core/utils/money_formatter.dart';
import 'order_models.dart';

class OrdersTab extends ConsumerWidget {
  const OrdersTab({super.key});

  void _showFirestoreJson(BuildContext context, ShopOrder order) {
    final String pretty =
        const JsonEncoder.withIndent('  ').convert(order.toFirestoreMap());
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text('Firestore Document · ${order.orderId}'),
        content: SingleChildScrollView(
          child: SelectableText(
            pretty,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ShopOrder> orders = ref.watch(ordersProvider);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: orders.length,
      itemBuilder: (BuildContext context, int index) {
        final ShopOrder o = orders[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OrbitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(o.orderId,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        o.status,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${o.dateLabel} · ${o.itemCount} items${o.promoCode != null ? ' · Promo: ${o.promoCode}' : ''}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 10),
                ...o.summaryLines.map(
                  (String line) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text('• $line', style: const TextStyle(fontSize: 13)),
                  ),
                ),
                const Divider(height: 18, color: Color(0xFF233055)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Paid: ${formatUsdCents(o.totalCents)}',
                      style:
                          const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _showFirestoreJson(context, o),
                      icon: const Icon(Icons.code, size: 16),
                      label: const Text('Firestore JSON'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
