import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/format.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sub_scaffold.dart';

class QrisScreen extends StatelessWidget {
  final String orderId;
  const QrisScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final order = state.orderById(orderId);
    if (order == null) {
      return const SubScaffold(
        title: 'Bayar dengan QRIS',
        child: Center(child: Text('Pesanan tidak ditemukan')),
      );
    }
    final total = order.subtotal; // QRIS tanpa biaya antar jemput

    return SubScaffold(
      title: 'Bayar dengan QRIS',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: const Color(0xFFE6ECF8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                Text(
                  rupiah(total),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: QrImageView(
                data: 'FUDTRY-${order.id}-$total',
                version: QrVersions.auto,
                size: 160,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'Pindai kode QR',
              style: TextStyle(fontSize: 13.5, color: AppColors.text),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Buka aplikasi pembayaran pilihanmu dan pindai kode di atas.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Saya Sudah Bayar',
            onPressed: () async {
              final err = await context.read<AppState>().payQris(order);
              if (!context.mounted) return;
              if (err != null) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                return;
              }
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.orderStatus,
                ModalRoute.withName(AppRoutes.shell),
                arguments: order.id,
              );
            },
          ),
        ],
      ),
    );
  }
}
