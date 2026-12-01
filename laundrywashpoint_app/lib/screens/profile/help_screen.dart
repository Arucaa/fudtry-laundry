import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../widgets/sub_scaffold.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _contact(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hubungi Fudtry'),
        content: const Text('Admin Fudtry Laundry:\n${AppConst.helpPhone}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubScaffold(
      title: 'Bantuan',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.auto_awesome, color: AppColors.navy),
              ),
              const SizedBox(height: 18),
              const Text(
                'Ada yang bisa kami bantu?',
                style: TextStyle(fontSize: 18, color: AppColors.text),
              ),
              const SizedBox(height: 8),
              const Text(
                'Hubungi tim Fudtry Laundry untuk pertanyaan seputar pesanan, pembayaran, dan layanan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => _contact(context),
                icon: const Icon(Icons.phone_outlined, size: 18),
                label: const Text('Hubungi Fudtry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
