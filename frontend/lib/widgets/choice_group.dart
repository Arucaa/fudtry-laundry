import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Label + deretan chip pilihan.
class ChoiceGroup extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const ChoiceGroup({super.key, required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ],
    );
  }
}
