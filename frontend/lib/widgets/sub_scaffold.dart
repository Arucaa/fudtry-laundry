import 'package:flutter/material.dart';
import 'back_header.dart';

/// Kerangka halaman dalam: BackHeader + isi.
class SubScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  const SubScaffold({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          BackHeader(title: title),
          Expanded(child: child),
        ],
      ),
    );
  }
}
