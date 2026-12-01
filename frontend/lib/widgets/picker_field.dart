import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Kolom tanggal/jam yang diketuk untuk membuka picker.
class PickerField extends StatelessWidget {
  final String label;
  final String hint;
  final String? value;
  final IconData icon;
  final VoidCallback onTap;

  const PickerField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.onTap,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: value != null ? FontWeight.w700 : FontWeight.w400,
                      color: value != null ? AppColors.text : AppColors.muted,
                    ),
                  ),
                ),
                Icon(icon, size: 18, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
