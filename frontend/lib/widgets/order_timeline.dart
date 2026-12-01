import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'app_card.dart';

/// Kartu "Perjalanan Pesanan" (9 tahap).
class OrderTimeline extends StatelessWidget {
  final Order order;
  const OrderTimeline({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    const all = OrderStatus.values;
    final cur = order.status.index;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Perjalanan Pesanan',
            style: TextStyle(fontSize: 14.5, color: AppColors.text),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < all.length; i++)
            _Step(
              status: all[i],
              index: i,
              cur: cur,
              last: i == all.length - 1,
              time: order.history[all[i]],
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final OrderStatus status;
  final int index;
  final int cur;
  final bool last;
  final DateTime? time;

  const _Step({
    required this.status,
    required this.index,
    required this.cur,
    required this.last,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final done = index < cur;
    final current = index == cur;
    final future = index > cur;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                _Dot(number: index + 1, done: done, current: current),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: done ? AppColors.navy : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: future ? const Color(0xFF55607C) : AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status.description,
                    style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                  ),
                  if (time != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      dateTimeShort(time!),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final int number;
  final bool done;
  final bool current;
  const _Dot({required this.number, required this.done, required this.current});

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.navy,
        ),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: current ? AppColors.blueLight : Colors.white,
        border: Border.all(
          color: current ? AppColors.pink : AppColors.border,
          width: 2,
        ),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: current ? AppColors.navy : AppColors.muted,
        ),
      ),
    );
  }
}
