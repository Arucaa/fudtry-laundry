import 'package:flutter/material.dart';
import '../../core/format.dart';
import '../../core/theme.dart';

/// Baris "Perkiraan Harga: Rp. 30.000".
class PriceEstimateRow extends StatelessWidget {
  final int price;
  const PriceEstimateRow({super.key, required this.price});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Perkiraan Harga:',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ),
        Text(
          rupiahDot(price),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
      ],
    );
  }
}
