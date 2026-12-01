import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/gradient_header.dart';

/// Header Beranda: logo, lonceng, sapaan, dan kartu "Pesanan Berjalan".
class HomeHeader extends StatelessWidget {
  final String name;
  final int unread;
  final int activeCount;
  final VoidCallback onBell;

  const HomeHeader({
    super.key,
    required this.name,
    required this.unread,
    required this.activeCount,
    required this.onBell,
  });

  static const _cardHeight = 82.0;
  static const _overlap = 36.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            GradientHeader(
              bottomPadding: _cardHeight - _overlap + 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 32, radius: 9),
                      const SizedBox(width: 8),
                      const Text(
                        '',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      _Bell(count: unread, onTap: onBell),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Halo, $name',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 270),
                    child: const Text(
                      'Selamat datang di Fudtry Laundry, Selamat Mencuci.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: -_overlap,
              child: Container(
                height: _cardHeight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x401A2F6E),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pesanan Berjalan',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$activeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.auto_awesome,
                        color: Colors.white, size: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: _overlap + 16),
      ],
    );
  }
}

class _Bell extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _Bell({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_none,
                color: Colors.white, size: 20),
          ),
          if (count > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.pink,
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
