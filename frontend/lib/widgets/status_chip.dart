import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';

class StatusChip extends StatelessWidget {
  final OrderStatus status;
  final bool cancelled;
  const StatusChip({super.key, required this.status, this.cancelled = false});

  (Color, Color) _colors() {
    if (cancelled) return (const Color(0xFFFDE2E2), AppColors.danger);
    switch (status) {
      case OrderStatus.selesai:
        return (AppColors.successLight, AppColors.success);
      case OrderStatus.menungguPembayaran:
        return (AppColors.warningLight, const Color(0xFF9A3412));
      case OrderStatus.dalamPengiriman:
        return (const Color(0xFFEDE9FE), const Color(0xFF6D28D9));
      case OrderStatus.menungguDijemput:
        return (const Color(0xFFE5E9F2), AppColors.muted);
      default:
        return (AppColors.blueLight, AppColors.blue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        cancelled ? 'Dibatalkan' : status.label,
        style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
