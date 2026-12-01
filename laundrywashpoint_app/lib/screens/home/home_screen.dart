import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/app_card.dart';
import '../../widgets/error_notice.dart';
import '../../widgets/order_card.dart';
import '../../widgets/peach_banner.dart';
import '../../widgets/section_header.dart';
import '../../widgets/service_tile.dart';
import 'home_header.dart';
import 'pickup_cta_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final active = s.activeOrders;
    final awaiting = s.awaitingPayment;

    return RefreshIndicator(
      onRefresh: s.refresh,
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        HomeHeader(
          name: s.user?.firstName ?? '',
          unread: s.unreadCount,
          activeCount: active.length,
          onBell: () => s.goTab(2),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (s.error != null) ...[
                ErrorNotice(message: s.error!, onRetry: s.refresh),
                const SizedBox(height: 12),
              ],
              if (awaiting != null) ...[
                PeachBanner(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.payment,
                    arguments: awaiting.id,
                  ),
                  child: PeachBanner.titleSub(
                    'Pembayaran menunggu',
                    'Pilih metode agar pesanan segera dicuci',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              PickupCtaCard(
                onTap: () => Navigator.pushNamed(context, AppRoutes.createOrder),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Pesanan Aktif',
                action: 'Lihat semua',
                onAction: () => s.goTab(1),
              ),
              const SizedBox(height: 12),
              if (active.isEmpty)
                const AppCard(
                  child: Text(
                    'Belum ada pesanan aktif.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                )
              else
                OrderCard(
                  order: active.first,
                  showDescription: true,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.orderStatus,
                    arguments: active.first.id,
                  ),
                ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Layanan Fudtry',
                action: 'Daftar Harga',
                onAction: () => Navigator.pushNamed(context, AppRoutes.priceList),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.8,
                children: [
                  for (final svc in s.services)
                    ServiceTile(
                      service: svc,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.createOrder,
                        arguments: svc.name,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
    );
  }
}
