import 'package:flutter/material.dart';

/// Circular cute puppy profile avatar drawn with [CustomPaint].
class PuppyAvatar extends StatelessWidget {
  const PuppyAvatar({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFEAF2FF),
        border: Border.all(color: const Color(0xFF93C5FD), width: 1.8),
      ),
      child: ClipOval(
        child: CustomPaint(size: Size(size, size), painter: _PuppyPainter()),
      ),
    );
  }
}

class _PuppyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final earPaint = Paint()..color = const Color(0xFFB45309);
    final facePaint = Paint()..color = const Color(0xFFFDE68A);
    final muzzlePaint = Paint()..color = const Color(0xFFFFFBEB);
    final darkPaint = Paint()..color = const Color(0xFF1F2937);
    final blushPaint = Paint()
      ..color = const Color(0xFFFCA5A5).withValues(alpha: 0.7);

    // Floppy ears
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.22, h * 0.52),
        width: w * 0.24,
        height: h * 0.44,
      ),
      earPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.78, h * 0.52),
        width: w * 0.24,
        height: h * 0.44,
      ),
      earPaint,
    );

    // Head
    canvas.drawCircle(Offset(w * 0.5, h * 0.54), w * 0.31, facePaint);

    // Muzzle
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.64),
        width: w * 0.32,
        height: h * 0.22,
      ),
      muzzlePaint,
    );

    // Eyes
    canvas.drawCircle(Offset(w * 0.39, h * 0.48), w * 0.042, darkPaint);
    canvas.drawCircle(Offset(w * 0.61, h * 0.48), w * 0.042, darkPaint);

    // Blush
    canvas.drawCircle(Offset(w * 0.31, h * 0.58), w * 0.05, blushPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.58), w * 0.05, blushPaint);

    // Nose
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.59),
        width: w * 0.11,
        height: w * 0.075,
      ),
      darkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
