import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Info biru, contoh: "Harga dihitung setelah ditimbang".
class BlueNotice extends StatelessWidget {
  final String text;
  const BlueNotice({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD3E3F8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, size: 18, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
