import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Latar merah saat item digeser untuk dihapus.
class DismissBackground extends StatelessWidget {
  const DismissBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFEE2E2),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Icon(Icons.delete_outline, color: AppColors.danger),
    );
  }
}
