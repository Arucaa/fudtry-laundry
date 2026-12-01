import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/theme.dart';

/// Foto profil. Ganti file assets/images/avatar.png (nama file sama)
/// atau nanti sambungkan ke foto dari API.
class ProfileAvatar extends StatelessWidget {
  final double size;
  final String initials;
  const ProfileAvatar({super.key, this.size = 56, this.initials = '?'});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.blueLight,
      ),
      child: ClipOval(
        child: Image.asset(
          AppConst.avatarAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              initials,
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
