import 'package:flutter/material.dart';

/// MiloAvatar — Custom painted SVG buddy, ported from the React Milo SVG component.
/// Flutter mapping: StatelessWidget wrapping a CustomPaint.
/// Moods: happy | cheer | think | listen | calm
enum MiloMood { happy, cheer, think, listen, calm }

/// Buddy colour sets (body + leaf colour pairs)
const _buddyColors = {
  'milo':  {'body': Color(0xFF6E5BF0), 'leaf': Color(0xFF7DCB4B)},
  'pip':   {'body': Color(0xFF37B4F0), 'leaf': Color(0xFF1FBF8F)},
  'tango': {'body': Color(0xFFFF7B6B), 'leaf': Color(0xFFFFC542)},
  'nova':  {'body': Color(0xFFFF8FC0), 'leaf': Color(0xFF6E5BF0)},
};

class MiloAvatar extends StatefulWidget {
  final double size;
  final MiloMood mood;
  final String buddy;
  final bool animate;

  const MiloAvatar({
    super.key,
    this.size = 96,
    this.mood = MiloMood.happy,
    this.buddy = 'milo',
    this.animate = true,
  });

  @override
  State<MiloAvatar> createState() => _MiloAvatarState();
}

class _MiloAvatarState extends State<MiloAvatar> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _bob;
  late final Animation<double> _sway;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))..repeat(reverse: true);
    _bob  = Tween<double>(begin: 0, end: -7).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _sway = Tween<double>(begin: -3, end: 3).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colors = _buddyColors[widget.buddy] ?? _buddyColors['milo']!;
    final body = colors['body']!;
    final leaf = colors['leaf']!;

    if (!widget.animate) {
      return SizedBox(
        width: widget.size, height: widget.size,
        child: CustomPaint(painter: _MiloPainter(body: body, leaf: leaf, mood: widget.mood, leafAngle: 0, yOffset: 0)),
      );
    }

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _bob.value),
        child: SizedBox(
          width: widget.size, height: widget.size,
          child: CustomPaint(painter: _MiloPainter(body: body, leaf: leaf, mood: widget.mood, leafAngle: _sway.value * 3.14159 / 180, yOffset: _bob.value)),
        ),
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

  const _MiloPainter({required this.body, required this.leaf, required this.mood, required this.leafAngle, required this.yOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 104.0; // scale factor from 104px viewBox
    final p = Paint()..isAntiAlias = true;

    // Shadow ellipse
    p.color = body.withOpacity(0.16);
    canvas.drawOval(Rect.fromCenter(center: Offset(52 * s, 95 * s), width: 52 * s, height: 12 * s), p);

    // Body blob (simplified as rounded rect / oval for now)
    p.color = body;
    canvas.drawOval(Rect.fromCenter(center: Offset(52 * s, 56 * s), width: 76 * s, height: 78 * s), p);

    // Cheeks
    p.color = const Color(0xFFFF8FC0).withOpacity(0.65);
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
        canvas.drawCircle(Offset(40 * s, 52 * s), 5.5 * s, p);
        canvas.drawCircle(Offset(64 * s, 52 * s), 5.5 * s, p);
      case MiloMood.think:
        canvas.drawCircle(Offset(42 * s, 50 * s), 5 * s, p);
        canvas.drawCircle(Offset(66 * s, 50 * s), 5 * s, p);
      case MiloMood.cheer:
        final ep = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 5 * s..strokeCap = StrokeCap.round;
        final e1 = Path()..moveTo(34 * s, 54 * s)..quadraticBezierTo(40 * s, 45 * s, 46 * s, 54 * s);
        final e2 = Path()..moveTo(58 * s, 54 * s)..quadraticBezierTo(64 * s, 45 * s, 70 * s, 54 * s);
        canvas.drawPath(e1, ep); canvas.drawPath(e2, ep);
      case MiloMood.calm:
        final ep = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 5 * s..strokeCap = StrokeCap.round;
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
      case MiloMood.happy:  mp.moveTo(42*s,66*s); mp.quadraticBezierTo(52*s,76*s,62*s,66*s);
      case MiloMood.cheer:  mp.moveTo(38*s,64*s); mp.quadraticBezierTo(52*s,80*s,66*s,64*s);
      case MiloMood.think:  mp.moveTo(44*s,68*s); mp.quadraticBezierTo(52*s,63*s,60*s,68*s);
      case MiloMood.listen: mp.moveTo(46*s,66*s); mp.quadraticBezierTo(52*s,74*s,58*s,66*s);
      case MiloMood.calm:   mp.moveTo(44*s,67*s); mp.lineTo(60*s,67*s);
    }
    canvas.drawPath(mp, p);
  }

  @override
  bool shouldRepaint(_MiloPainter old) =>
      old.mood != mood || old.leafAngle != leafAngle || old.body != body;
}
