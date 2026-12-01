import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/order_card.dart';
import '../../widgets/tab_header.dart';
import 'orders_tabs.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<AppState>().orders;
    final list = switch (_tab) {
      1 => all.where((o) => !o.isDone && !o.cancelled).toList(),
      2 => all.where((o) => o.isDone).toList(),
      _ => all,
    };

    return Column(
      children: [
        const TabHeader(title: 'Pesanan Saya'),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<AppState>().loadOrders(),
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              OrdersTabs(index: _tab, onChanged: (i) => setState(() => _tab = i)),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text(
                      'Belum ada pesanan.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ),
              for (final o in list) ...[
                OrderCard(
                  order: o,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.orderStatus,
                    arguments: o.id,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
          ),
        ),
      ],
    );
  }
}
