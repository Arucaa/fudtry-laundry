import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Tombol "Batalkan Pesanan" (hanya sebelum dijemput).
class CancelOrderButton extends StatelessWidget {
  final VoidCallback onTap;
  const CancelOrderButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.cancel_outlined, size: 18),
        label: const Text('Batalkan Pesanan'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.danger,
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFF5B5B5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
