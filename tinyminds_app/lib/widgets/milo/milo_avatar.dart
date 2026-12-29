import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_settings_provider.dart';

/// MiloMood: happy | cheer | think | listen | calm
enum MiloMood { happy, cheer, think, listen, calm }

/// Buddy colour sets (body + leaf colour pairs)
const _buddyColors = {
  'milo':  {'body': Color(0xFF6E5BF0), 'leaf': Color(0xFF7DCB4B)},
  'pip':   {'body': Color(0xFF37B4F0), 'leaf': Color(0xFF1FBF8F)},
  'tango': {'body': Color(0xFFFF7B6B), 'leaf': Color(0xFFFFC542)},
  'nova':  {'body': Color(0xFFFF8FC0), 'leaf': Color(0xFF6E5BF0)},
};

class MiloAvatar extends ConsumerStatefulWidget {
  final double size;
  final MiloMood mood;
  final String? buddy;
  final bool animate;

  const MiloAvatar({
    super.key,
    this.size = 96,
    this.mood = MiloMood.happy,
    this.buddy,
    this.animate = true,
  });

  @override
  ConsumerState<MiloAvatar> createState() => _MiloAvatarState();
}

class _MiloAvatarState extends ConsumerState<MiloAvatar> with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final Animation<double> _bob;
  late final Animation<double> _sway;

  late final AnimationController _entranceCtrl;
  late final Animation<double> _scaleIn;

  late final AnimationController _blinkCtrl;
  late final Animation<double> _blink;

  late final AnimationController _cheerCtrl;
  late final Animation<double> _cheerBounce;

  @override
  void initState() {
    super.initState();

    // 1. Entrance animation (gentle scale & ease-out)
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleIn = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutBack),
    );
    _entranceCtrl.forward();

    // 2. Idle float & sway
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _bob = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _idleCtrl, curve: Curves.easeInOut),
    );
    _sway = Tween<double>(begin: -2.8, end: 2.8).animate(
      CurvedAnimation(parent: _idleCtrl, curve: Curves.easeInOut),
    );

    // 3. Subtle Eye Blinking: repeats periodically
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    // Blink happens between 0.90 and 0.95 of the cycle (~160ms)
    _blink = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(0.0), weight: 90),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 3,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 3,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.0), weight: 4),
    ]).animate(_blinkCtrl);

    // 4. Celebratory cheer bounce (used when mood == MiloMood.cheer)
    _cheerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _cheerBounce = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _cheerCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _idleCtrl.dispose();
    _blinkCtrl.dispose();
    _cheerCtrl.dispose();
    super.dispose();
  }

  String _resolveBuddy() {
    if (widget.buddy != null && widget.buddy!.isNotEmpty) {
      return widget.buddy!;
    }
    try {
      return ref.watch(appSettingsProvider).buddy;
    } catch (_) {
      return 'milo';
    }
  }

  bool _isMotionReduced() {
    try {
      if (ref.watch(appSettingsProvider).reduceMotion) return true;
    } catch (_) {}
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final activeBuddy = _resolveBuddy();
    final colors = _buddyColors[activeBuddy] ?? _buddyColors['milo']!;
    final body = colors['body']!;
    final leaf = colors['leaf']!;

    final reduceMotion = _isMotionReduced() || MediaQuery.of(context).disableAnimations;

    if (!widget.animate || reduceMotion) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _MiloPainter(
            body: body,
            leaf: leaf,
            mood: widget.mood,
            leafAngle: 0,
            yOffset: 0,
            blink: 0,
          ),
        ),
      );
    }

    final isCheer = widget.mood == MiloMood.cheer;

    return ScaleTransition(
      scale: _scaleIn,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idleCtrl, _blinkCtrl, _cheerCtrl]),
        builder: (context, child) {
          final y = isCheer ? _cheerBounce.value : _bob.value;
          final swayAngle = isCheer ? (_sway.value * 1.5) : _sway.value;
          final blinkVal = isCheer ? 0.0 : _blink.value;

          return Transform.translate(
            offset: Offset(0, y),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _MiloPainter(
                  body: body,
                  leaf: leaf,
                  mood: widget.mood,
                  leafAngle: swayAngle * math.pi / 180,
                  yOffset: y,
                  blink: blinkVal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiloPainter extends CustomPainter {
  final Color body;
  final Color leaf;
  final MiloMood mood;
  final double leafAngle;
  final double yOffset;
  final double blink;

  const _MiloPainter({
    required this.body,
    required this.leaf,
    required this.mood,
    required this.leafAngle,
    required this.yOffset,
    required this.blink,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 104.0; // scale factor from 104px viewBox
    final p = Paint()..isAntiAlias = true;

    // Shadow ellipse
    p.color = body.withValues(alpha: 0.16);
    canvas.drawOval(Rect.fromCenter(center: Offset(52 * s, 95 * s), width: 52 * s, height: 12 * s), p);

    // Body blob
    p.color = body;
    canvas.drawOval(Rect.fromCenter(center: Offset(52 * s, 56 * s), width: 76 * s, height: 78 * s), p);

    // Cheeks
    p.color = const Color(0xFFFF8FC0).withValues(alpha: 0.65);
    canvas.drawOval(Rect.fromCenter(center: Offset(29 * s, 64 * s), width: 14 * s, height: 9 * s), p);
    canvas.drawOval(Rect.fromCenter(center: Offset(75 * s, 64 * s), width: 14 * s, height: 9 * s), p);

    // Eyes
    _drawEyes(canvas, s, p);

    // Mouth
    _drawMouth(canvas, s, p);

    // Leaf stem + leaf with sway
    canvas.save();
    canvas.translate(52 * s, 16 * s);
    canvas.rotate(leafAngle);
    canvas.translate(-52 * s, -16 * s);

    p.color = leaf;
    p.strokeWidth = 5 * s;
    p.style = PaintingStyle.stroke;
    p.strokeCap = StrokeCap.round;
    final stemPath = Path()..moveTo(52 * s, 16 * s)..lineTo(52 * s, 4 * s);
    canvas.drawPath(stemPath, p);

    p.style = PaintingStyle.fill;
    final leafPath = Path()
      ..moveTo(52 * s, 8 * s)
      ..cubicTo(59 * s, -1 * s, 68 * s, 2 * s, 68 * s, 2 * s)
      ..cubicTo(66 * s, 12 * s, 58 * s, 13 * s, 52 * s, 8 * s);
    canvas.drawPath(leafPath, p);
    canvas.restore();
  }

  void _drawEyes(Canvas canvas, double s, Paint p) {
    p.style = PaintingStyle.fill;
    p.color = Colors.white;

    switch (mood) {
      case MiloMood.happy:
      case MiloMood.listen:
        if (blink > 0.4) {
          // Closed eyelid arc during blink
          final ep = Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5 * s
            ..strokeCap = StrokeCap.round;
          final e1 = Path()..moveTo(35 * s, 53 * s)..quadraticBezierTo(40 * s, 56 * s, 45 * s, 53 * s);
          final e2 = Path()..moveTo(59 * s, 53 * s)..quadraticBezierTo(64 * s, 56 * s, 69 * s, 53 * s);
          canvas.drawPath(e1, ep);
          canvas.drawPath(e2, ep);
        } else {
          final verticalSquash = (1.0 - blink).clamp(0.2, 1.0);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(40 * s, 52 * s), width: 11 * s, height: 11 * s * verticalSquash),
            p,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(64 * s, 52 * s), width: 11 * s, height: 11 * s * verticalSquash),
            p,
          );
        }
      case MiloMood.think:
        if (blink > 0.4) {
          final ep = Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5 * s
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(Offset(37 * s, 51 * s), Offset(47 * s, 51 * s), ep);
          canvas.drawLine(Offset(61 * s, 51 * s), Offset(71 * s, 51 * s), ep);
        } else {
          final verticalSquash = (1.0 - blink).clamp(0.2, 1.0);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(42 * s, 50 * s), width: 10 * s, height: 10 * s * verticalSquash),
            p,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(66 * s, 50 * s), width: 10 * s, height: 10 * s * verticalSquash),
            p,
          );
        }
      case MiloMood.cheer:
        final ep = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * s
          ..strokeCap = StrokeCap.round;
        final e1 = Path()..moveTo(34 * s, 54 * s)..quadraticBezierTo(40 * s, 45 * s, 46 * s, 54 * s);
        final e2 = Path()..moveTo(58 * s, 54 * s)..quadraticBezierTo(64 * s, 45 * s, 70 * s, 54 * s);
        canvas.drawPath(e1, ep);
        canvas.drawPath(e2, ep);
      case MiloMood.calm:
        final ep = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * s
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(34 * s, 53 * s), Offset(46 * s, 53 * s), ep);
        canvas.drawLine(Offset(58 * s, 53 * s), Offset(70 * s, 53 * s), ep);
    }
  }

  void _drawMouth(Canvas canvas, double s, Paint p) {
    p.style = PaintingStyle.stroke;
    p.color = Colors.white;
    p.strokeWidth = 5 * s;
    p.strokeCap = StrokeCap.round;
    final mp = Path();
    switch (mood) {
      case MiloMood.happy:
        mp.moveTo(42 * s, 66 * s);
        mp.quadraticBezierTo(52 * s, 76 * s, 62 * s, 66 * s);
      case MiloMood.cheer:
        mp.moveTo(38 * s, 64 * s);
        mp.quadraticBezierTo(52 * s, 80 * s, 66 * s, 64 * s);
      case MiloMood.think:
        mp.moveTo(44 * s, 68 * s);
        mp.quadraticBezierTo(52 * s, 63 * s, 60 * s, 68 * s);
      case MiloMood.listen:
        mp.moveTo(46 * s, 66 * s);
        mp.quadraticBezierTo(52 * s, 74 * s, 58 * s, 66 * s);
      case MiloMood.calm:
        mp.moveTo(44 * s, 67 * s);
        mp.lineTo(60 * s, 67 * s);
    }
    canvas.drawPath(mp, p);
  }

  @override
  bool shouldRepaint(_MiloPainter old) =>
      old.mood != mood ||
      old.leafAngle != leafAngle ||
      old.body != body ||
      old.leaf != leaf ||
      old.blink != blink ||
      old.yOffset != yOffset;
}
