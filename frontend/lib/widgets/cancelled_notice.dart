import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';

/// Info merah untuk pesanan yang sudah dibatalkan.
class CancelledNotice extends StatelessWidget {
  final DateTime? time;
  const CancelledNotice({super.key, this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF5B5B5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cancel_outlined, size: 20, color: AppColors.danger),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan dibatalkan',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time == null
                      ? 'Pesanan ini tidak akan dijemput.'
                      : 'Dibatalkan pada ${dateTimeShort(time!)}. Pesanan ini tidak akan dijemput.',
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFFB91C1C)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
