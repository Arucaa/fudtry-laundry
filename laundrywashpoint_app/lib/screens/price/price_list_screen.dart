import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/sub_scaffold.dart';
import 'price_card.dart';

class PriceListScreen extends StatelessWidget {
  const PriceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final services = state.services;

    return SubScaffold(
      title: 'Daftar Harga',
      child: RefreshIndicator(
        onRefresh: state.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Layanan & Harga',
              style: TextStyle(fontSize: 22, color: AppColors.navy),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih layanan yang sesuai kebutuhanmu.',
              style: TextStyle(fontSize: 11, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(width: 40, height: 2.5, color: AppColors.pink),
            ),
            const SizedBox(height: 16),
            if (services.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(
                  child: Text(
                    'Daftar layanan belum dimuat. Tarik ke bawah untuk memuat ulang.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
              ),
            for (final svc in services) ...[
              PriceCard(service: svc),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
