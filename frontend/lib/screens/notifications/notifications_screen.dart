import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/confirm_sheet.dart';
import '../../widgets/dismiss_background.dart';
import '../../widgets/tab_header.dart';
import 'notification_tile.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _clearAll(BuildContext context) {
    showConfirmSheet(
      context,
      icon: Icons.delete_outline,
      title: 'Hapus semua notifikasi?',
      message: 'Semua notifikasi akan dihapus. Pesananmu tidak ikut terhapus.',
      cancelLabel: 'Batal',
      confirmLabel: 'Ya, Hapus',
      onConfirm: () async {
        final err = await context.read<AppState>().clearNotifications();
        if (err != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.notifications;

    return Column(
      children: [
        const TabHeader(title: 'Notifikasi'),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
            child: Row(
              children: [
                const Text(
                  'Geser ke kiri untuk menghapus',
                  style: TextStyle(fontSize: 10, color: AppColors.muted),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _clearAll(context),
                  child: const Text(
                    'Hapus semua',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: state.loadNotifications,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 160),
                      Center(
                        child: Text(
                          'Belum ada notifikasi.',
                          style: TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (_, i) {
                      final n = items[i];
                      return Dismissible(
                        key: ObjectKey(n),
                        direction: DismissDirection.endToStart,
                        background: const DismissBackground(),
                        onDismissed: (_) {
                          state.deleteNotification(n);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.clearSnackBars();
                          messenger.showSnackBar(
                            SnackBar(
                              content: const Text('Notifikasi dihapus'),
                              action: SnackBarAction(
                                label: 'Urungkan',
                                onPressed: () => state.restoreNotification(n, i),
                              ),
                            ),
                          );
                        },
                        child: NotificationTile(
                          item: n,
                          onTap: () {
                            state.markRead(n);
                            final o = n.pesananId == null
                                ? null
                                : state.orderByDbId(n.pesananId!);
                            if (o != null) {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.orderStatus,
                                arguments: o.id,
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
