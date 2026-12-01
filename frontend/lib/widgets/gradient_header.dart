import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Header biru dengan lingkaran dekoratif. Sudah menangani status bar.
class GradientHeader extends StatelessWidget {
  final Widget child;
  final double bottomPadding;
  const GradientHeader({super.key, required this.child, this.bottomPadding = 16});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -56,
              child: Container(
                width: 170,
                height: 170,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x1FFFFFFF),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPadding),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
