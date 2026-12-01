import 'package:flutter/material.dart';

/// Banner oranye muda (pembayaran menunggu, siapkan uang tunai, dll).
class PeachBanner extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const PeachBanner({super.key, required this.child, this.onTap});

  /// Judul tebal + subjudul, dipakai banner yang bisa diketuk.
  static Widget titleSub(String title, String sub) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF9A3412),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFFB45309)),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF3E8),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF7D5B5)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 20,
                color: Color(0xFF9A3412),
              ),
              const SizedBox(width: 12),
              Expanded(child: child),
              if (onTap != null)
                const Icon(Icons.chevron_right, color: Color(0xFF9A3412)),
            ],
          ),
        ),
      ),
    );
  }
}
