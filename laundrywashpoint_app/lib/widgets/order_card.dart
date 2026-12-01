import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'app_card.dart';
import 'status_chip.dart';

/// Kartu pesanan. showDescription=true untuk Beranda (deskripsi status),
/// false untuk daftar Pesanan Saya (harga).
class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final bool showDescription;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.showDescription = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.id,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              StatusChip(status: order.status, cancelled: order.cancelled),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            order.service.name,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: showDescription ? FontWeight.w800 : FontWeight.w500,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            showDescription ? order.status.description : rupiah(order.total),
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
