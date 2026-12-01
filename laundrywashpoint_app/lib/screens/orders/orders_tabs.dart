import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Segmented tab Semua / Berjalan / Selesai.
class OrdersTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const OrdersTabs({super.key, required this.index, required this.onChanged});

  static const _labels = ['Semua', 'Berjalan', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index == i ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: index == i ? FontWeight.w800 : FontWeight.w500,
                      color: index == i ? AppColors.navy : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
