import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/format.dart';
import '../../core/routes.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/bill_card.dart';
import '../../widgets/blue_notice.dart';
import '../../widgets/cancel_order_button.dart';
import '../../widgets/cancelled_notice.dart';
import '../../widgets/confirm_sheet.dart';
import '../../widgets/order_timeline.dart';
import '../../widgets/peach_banner.dart';
import '../../widgets/sub_scaffold.dart';
import 'order_summary_card.dart';

class OrderStatusScreen extends StatelessWidget {
  final String orderId;
  const OrderStatusScreen({super.key, required this.orderId});

  void _askCancel(BuildContext context, Order o) {
    showConfirmSheet(
      context,
      icon: Icons.cancel_outlined,
      title: 'Batalkan pesanan?',
      message: 'Pesanan ${o.id} akan dibatalkan dan tidak akan dijemput.',
      cancelLabel: 'Kembali',
      confirmLabel: 'Ya, Batalkan',
      onConfirm: () async {
        final err = await context.read<AppState>().cancelOrder(o);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err ?? 'Pesanan dibatalkan')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final o = state.orderById(orderId);
    if (o == null) {
      return const SubScaffold(
        title: 'Status Pesanan',
        child: Center(child: Text('Pesanan tidak ditemukan')),
      );
    }

    const gap = SizedBox(height: 14);

    // Pesanan dibatalkan: ringkasan + info saja
    if (o.cancelled) {
      return SubScaffold(
        title: 'Status Pesanan',
        child: RefreshIndicator(
          onRefresh: state.loadOrders,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              OrderSummaryCard(order: o),
              gap,
              CancelledNotice(time: o.cancelledAt),
            ],
          ),
        ),
      );
    }

    final showCashBanner = o.status == OrderStatus.dalamPengiriman && o.isCashDue;

    return SubScaffold(
      title: 'Status Pesanan',
      child: RefreshIndicator(
        onRefresh: state.loadOrders,
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          OrderSummaryCard(order: o),
          if (o.needsPaymentChoice) ...[
            gap,
            PeachBanner(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.payment,
                arguments: o.id,
              ),
              child: PeachBanner.titleSub(
                'Pilih metode pembayaran',
                'Pesanan siap untuk dilanjutkan',
              ),
            ),
          ],
          gap,
          OrderTimeline(order: o),
          gap,
          if (o.billVisible)
            BillCard(order: o)
          else
            const BlueNotice(text: 'Harga dihitung setelah ditimbang'),
          if (showCashBanner) ...[
            gap,
            PeachBanner(
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9A3412)),
                  children: [
                    const TextSpan(text: 'Siapkan uang tunai sebesar '),
                    TextSpan(
                      text: rupiah(o.total),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (o.canCancel) ...[
            gap,
            CancelOrderButton(onTap: () => _askCancel(context, o)),
          ],
          gap,
          AdminPanel(order: o),
          const SizedBox(height: 12),
        ],
      ),
      ),
    );
  }
}
