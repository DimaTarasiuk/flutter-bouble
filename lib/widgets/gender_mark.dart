import 'package:flutter/material.dart';

class GenderMark extends StatelessWidget {
  final bool female;
  final Color color;
  final double size;

  const GenderMark({
    super.key,
    required this.female,
    required this.color,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GenderMarkPainter(female: female, color: color),
    );
  }
}

class _GenderMarkPainter extends CustomPainter {
  final bool female;
  final Color color;

  const _GenderMarkPainter({required this.female, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 22, size.height / 22);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (female) {
      canvas.drawCircle(const Offset(11, 8.5), 4.6, paint);
      canvas.drawLine(const Offset(11, 13.2), const Offset(11, 20), paint);
      canvas.drawLine(const Offset(8, 17), const Offset(14, 17), paint);
      return;
    }
    canvas.drawCircle(const Offset(9.2, 13.2), 4.6, paint);
    canvas.drawLine(const Offset(12.6, 9.8), const Offset(18.4, 4), paint);
    canvas.drawLine(const Offset(14.2, 4), const Offset(18.4, 4), paint);
    canvas.drawLine(const Offset(18.4, 4), const Offset(18.4, 8.2), paint);
  }

  @override
  bool shouldRepaint(covariant _GenderMarkPainter oldDelegate) =>
      oldDelegate.female != female || oldDelegate.color != color;
}
