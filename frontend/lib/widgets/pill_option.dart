import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Chip pilihan (layanan, kecepatan, pemisahan). Terpilih = pink + centang.
class PillOption extends StatelessWidget {
  final String label;
  final String? sub;
  final bool selected;
  final VoidCallback onTap;

  const PillOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    const pinkText = Color(0xFFBE185D);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.pinkLight : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? const Color(0xFFF4A6CB) : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 14, color: pinkText),
              const SizedBox(width: 6),
            ],
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  selected ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    color: selected ? pinkText : AppColors.text,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
                      color: selected ? pinkText : AppColors.muted,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
