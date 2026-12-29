import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

enum TmButtonVariant { primary, ghost, quiet, mint, coral }

class TmButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final TmButtonVariant variant;
  final bool fullWidth;
  final bool large;

  const TmButton({
    super.key, required this.child, this.onPressed,
    this.variant = TmButtonVariant.primary, this.fullWidth = false, this.large = false,
  });

  @override
  State<TmButton> createState() => _TmButtonState();
}

class _TmButtonState extends State<TmButton> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _press;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 80));
    _press = Tween<double>(begin: 0, end: 4).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Color _getBg(BuildContext context) => switch (widget.variant) {
    TmButtonVariant.primary => Theme.of(context).colorScheme.primary,
    TmButtonVariant.ghost   => AppColors.card,
    TmButtonVariant.quiet   => Colors.transparent,
    TmButtonVariant.mint    => AppColors.mint,
    TmButtonVariant.coral   => AppColors.coral,
  };

  Color _getShadow(BuildContext context) => switch (widget.variant) {
    TmButtonVariant.primary => MiloThemePalette.of(context).primaryDark,
    TmButtonVariant.ghost   => MiloThemePalette.of(context).line,
    TmButtonVariant.mint    => const Color(0xFF14906B),
    TmButtonVariant.coral   => const Color(0xFFD35848),
    _                       => Colors.transparent,
  };

  Color get _fg {
    if (widget.variant == TmButtonVariant.ghost || widget.variant == TmButtonVariant.quiet) {
      return AppColors.ink;
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final minH = widget.large ? 72.0 : 60.0;
    final bgColor = _getBg(context);
    final shadowColor = _getShadow(context);

    return AnimatedBuilder(
      animation: _press,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _press.value),
        child: child,
      ),
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => _ctrl.forward(),
        onTapUp: disabled ? null : (_) { _ctrl.reverse(); widget.onPressed?.call(); },
        onTapCancel: () => _ctrl.reverse(),
        child: Opacity(
          opacity: disabled ? 0.45 : 1.0,
          child: Container(
            constraints: BoxConstraints(minHeight: minH),
            width: widget.fullWidth ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: widget.large ? 34 : 26),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: widget.variant == TmButtonVariant.ghost ? Border.all(color: shadowColor, width: 3) : null,
              boxShadow: widget.variant != TmButtonVariant.quiet ? [
                BoxShadow(color: shadowColor, offset: Offset(0, 5 - _press.value), blurRadius: 0),
              ] : null,
            ),
            child: Center(
              child: DefaultTextStyle(
                style: GoogleFonts.baloo2(
                  fontSize: widget.large ? 21 : 18,
                  fontWeight: FontWeight.w700,
                  color: _fg,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

