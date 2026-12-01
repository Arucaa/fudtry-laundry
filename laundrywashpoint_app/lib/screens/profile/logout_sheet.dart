import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../data/app_state.dart';
import '../../widgets/confirm_sheet.dart';

/// Konfirmasi "Yakin mau logout?".
Future<void> showLogoutSheet(BuildContext context) {
  return showConfirmSheet(
    context,
    icon: Icons.logout,
    title: 'Yakin mau logout?',
    message: 'Kamu akan keluar dari akun Fudtry Laundry.',
    cancelLabel: 'Batal',
    confirmLabel: 'Ya, Logout',
    onConfirm: () async {
      await context.read<AppState>().logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    },
  );
}
