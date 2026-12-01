import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Teks pindah halaman: "Belum punya akun? **Daftar**"
class AuthLinkText extends StatelessWidget {
  final String prefix;
  final String action;
  final VoidCallback onTap;

  const AuthLinkText({
    super.key,
    required this.prefix,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
            children: [
              TextSpan(text: '$prefix '),
              TextSpan(
                text: action,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
