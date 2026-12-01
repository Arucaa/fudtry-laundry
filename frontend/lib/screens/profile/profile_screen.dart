import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../widgets/app_card.dart';
import '../../widgets/menu_tile.dart';
import '../../widgets/tab_header.dart';
import 'logout_sheet.dart';
import 'profile_header_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const divider = Divider(height: 1, indent: 16, endIndent: 16);

    return Column(
      children: [
        const TabHeader(title: 'Profil'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const ProfileHeaderCard(),
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    MenuTile(
                      icon: Icons.sell_outlined,
                      title: 'Update profil',
                      subtitle: 'Update data akun, lokasi, password, dll.',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                    ),
                    divider,
                    MenuTile(
                      icon: Icons.auto_awesome,
                      title: 'Bantuan',
                      subtitle: 'Hubungi tim Fudtry Laundry',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.help),
                    ),
                    divider,
                    MenuTile(
                      icon: Icons.logout,
                      title: 'Logout',
                      subtitle: 'Keluar dari akun pelanggan',
                      danger: true,
                      onTap: () => showLogoutSheet(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
