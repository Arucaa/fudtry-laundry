import 'package:flutter/material.dart';

/// Lapisan loading yang menutup layar saat aksi ke server berjalan.
class BusyOverlay extends StatelessWidget {
  const BusyOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(dismissible: false, color: Color(0x55000000)),
        Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
