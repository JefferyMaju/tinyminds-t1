import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class TmCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double radius;
  final List<BoxShadow>? shadow;

  const TmCard({
    super.key, required this.child, this.padding, this.borderColor,
    this.onTap, this.radius = AppRadius.lg, this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppColors.line, width: 3),
        boxShadow: shadow ?? AppShadow.card,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return GestureDetector(
      onTap: onTap,
      child: content,
    );
  }
}
