import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class TmProgressBar extends StatelessWidget {
  final double value; // 0..100
  final Color? tone;
  final String? label;

  const TmProgressBar({super.key, required this.value, this.tone, this.label});

  @override
  Widget build(BuildContext context) {
    final t = tone ?? AppColors.mint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            Text('${value.round()}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          ]),
          const SizedBox(height: 6),
        ],
        LayoutBuilder(builder: (_, constraints) {
          return Container(
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE8FF),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.line, width: 2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (value.clamp(3, 100) / 100),
              child: Container(
                decoration: BoxDecoration(
                  color: t,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
