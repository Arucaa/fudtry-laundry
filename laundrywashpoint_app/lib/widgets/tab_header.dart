import 'package:flutter/material.dart';
import 'app_logo.dart';
import 'gradient_header.dart';

/// Header tab: logo + "Fudtry" di kiri, judul di tengah.
class TabHeader extends StatelessWidget {
  final String title;
  const TabHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return GradientHeader(
      child: Row(
        children: [
          const AppLogo(size: 30, radius: 8),
          const SizedBox(width: 8),
          const Text(
            'Fudtry',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 56),
        ],
      ),
    );
  }
}
