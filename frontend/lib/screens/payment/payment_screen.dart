import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../widgets/bill_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sub_scaffold.dart';
import 'payment_option_tile.dart';

class PaymentScreen extends StatefulWidget {
  final String orderId;
  const PaymentScreen({super.key, required this.orderId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _method = PaymentMethod.qris;

  Future<void> _continue(Order order) async {
    if (_method == PaymentMethod.qris) {
      Navigator.pushNamed(context, AppRoutes.qris, arguments: order.id);
      return;
    }
    // Tunai: bayar ke kurir, pesanan langsung lanjut Dicuci
    final err = await context.read<AppState>().chooseCash(order);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.orderStatus,
      ModalRoute.withName(AppRoutes.shell),
      arguments: order.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<AppState>().orderById(widget.orderId);
    if (order == null) {
      return const SubScaffold(
        title: 'Pembayaran',
        child: Center(child: Text('Pesanan tidak ditemukan')),
      );
    }

    return SubScaffold(
      title: 'Pembayaran',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BillCard(order: order),
          const SizedBox(height: 20),
          const Text(
            'Pilih Metode Pembayaran',
            style: TextStyle(fontSize: 13.5, color: AppColors.text),
          ),
          const SizedBox(height: 10),
          PaymentOptionTile(
            icon: Icons.qr_code_2,
            title: 'Bayar QRIS',
            subtitle: 'Bayar sekarang lewat aplikasi pembayaran',
            selected: _method == PaymentMethod.qris,
            onTap: () => setState(() => _method = PaymentMethod.qris),
          ),
          const SizedBox(height: 10),
          PaymentOptionTile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Bayar Tunai saat Pakaian Diantar',
            subtitle: 'Bayar kepada kurir saat pesanan tiba',
            selected: _method == PaymentMethod.tunai,
            onTap: () => setState(() => _method = PaymentMethod.tunai),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Lanjutkan Pembayaran',
            onPressed: () => _continue(order),
          ),
        ],
      ),
    );
  }
}
