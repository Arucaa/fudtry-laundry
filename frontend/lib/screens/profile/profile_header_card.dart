import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/app_card.dart';
import '../../widgets/profile_avatar.dart';

/// Kartu foto + nama + HP + alamat (Profil dan Update Profil).
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;
    if (user == null) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: Column(
          children: [
            ProfileAvatar(size: 56, initials: user.initials),
            const SizedBox(height: 12),
            Text(
              user.name,
              style: const TextStyle(fontSize: 16, color: AppColors.text),
            ),
            const SizedBox(height: 4),
            Text(
              phoneText(user.phone),
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
            const SizedBox(height: 10),
            Text(
              user.address,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
