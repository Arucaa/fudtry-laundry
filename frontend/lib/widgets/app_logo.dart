import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/theme.dart';

/// Logo aplikasi. Ganti file assets/images/logo.png dengan logomu
/// (nama file sama), tidak perlu ubah kode.
class AppLogo extends StatelessWidget {
  final double size;
  final double radius;
  const AppLogo({super.key, this.size = 32, this.radius = 10});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        AppConst.logoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: Colors.white,
          alignment: Alignment.center,
          child: Text(
            'FL',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: size * 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
