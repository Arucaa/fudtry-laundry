import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_chip.dart';

/// Kartu ringkasan: No. Pesanan, status, koli/berat, detail layanan, catatan.
class OrderSummaryCard extends StatelessWidget {
  final Order order;
  const OrderSummaryCard({super.key, required this.order});

  Widget _num(String value, String unit) => RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
          children: [
            TextSpan(
              text: '$value ',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            TextSpan(text: unit),
          ],
        ),
      );

  Widget _bold(String t) => Text(
        t,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final o = order;
    final qtyParts = o.summaryQtyText.split(' ');

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'No. Pesanan',
            style: TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            o.id,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          StatusChip(status: o.status, cancelled: o.cancelled),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _num('${o.koli}', 'koli'),
              _num(
                qtyParts.first,
                '${qtyParts.sublist(1).join(' ')} ${o.weightFinal ? 'pasti' : 'estimasi'}',
              ),
              if (o.hasDetail) ...[
                _bold(o.service.name),
                _bold(o.speedText),
                _bold(o.separation!),
              ],
            ],
          ),
          if (o.hasDetail) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 11, color: AppColors.text),
                children: [
                  const TextSpan(
                    text: 'Catatan:',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  if (o.note.isNotEmpty) TextSpan(text: ' ${o.note}'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
