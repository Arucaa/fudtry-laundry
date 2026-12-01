import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'app_card.dart';

/// Kartu "Rincian Tagihan" (dipakai di Status Pesanan dan Pembayaran).
class BillCard extends StatelessWidget {
  final Order order;
  const BillCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final o = order;
    final methodText = o.method?.label ?? 'Belum dipilih';

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rincian Tagihan',
            style: TextStyle(fontSize: 14.5, color: AppColors.text),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.service.name,
                      style: const TextStyle(fontSize: 12, color: AppColors.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o.billLine,
                      style: const TextStyle(fontSize: 10, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Text(
                rupiah(o.subtotal),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(fontSize: 12, color: AppColors.text),
                ),
              ),
              Text(
                rupiah(o.total),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 11, color: AppColors.muted),
                      children: [
                        const TextSpan(text: 'Metode '),
                        TextSpan(
                          text: methodText,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  o.paid ? 'Lunas' : 'Belum Dibayar',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: o.paid ? AppColors.success : AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
