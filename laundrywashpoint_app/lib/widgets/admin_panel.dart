import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../data/app_state.dart';
import '../models/models.dart';

/// Panel "Simulasi Admin" untuk demo pembaruan status dari laundry.
class AdminPanel extends StatefulWidget {
  final Order order;
  const AdminPanel({super.key, required this.order});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  bool _open = false;

  Future<void> _run(Future<String?> Function() action) async {
    final err = await action();
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  Widget _button(String label, VoidCallback? onTap) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE3E8F2),
          disabledForegroundColor: AppColors.muted,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final o = widget.order;

    Widget? action;
    String? helper;
    if (o.isDone) {
      action = _button('Pesanan Sudah Selesai', null);
    } else if (o.needsPaymentChoice) {
      action = null; // menunggu pelanggan memilih pembayaran
    } else if (o.status == OrderStatus.dalamPengiriman && o.isCashDue) {
      action = _button('Konfirmasi Tunai Diterima', () => _run(() => state.confirmCash(o)));
      helper = 'Konfirmasi tunai terlebih dahulu. Klik lagi untuk menyelesaikan pesanan.';
    } else {
      action = _button('Lanjut ke ${o.status.next!.label}', () => _run(() => state.advance(o)));
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E3F7)),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _open = !_open),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, size: 18, color: AppColors.navy),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Simulasi Admin',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.navy),
                ],
              ),
            ),
          ),
          if (_open) ...[
            const Divider(height: 1, color: Color(0xFFD5E3F7)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gunakan kontrol ini untuk mendemonstrasikan pembaruan status dari laundry.',
                    style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                  ),
                  if (action != null) ...[
                    const SizedBox(height: 12),
                    action,
                  ],
                  if (helper != null) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        helper,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
