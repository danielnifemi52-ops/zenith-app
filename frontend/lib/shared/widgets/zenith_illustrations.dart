import 'package:flutter/material.dart';
import 'package:zenith/core/theme.dart';

enum IllustrationType { focus, tasks, habits, notes, blocking }

class ZenithIllustration extends StatelessWidget {
  final IllustrationType type;
  final double size;

  const ZenithIllustration({
    super.key,
    required this.type,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _IllustrationPainter(type, ZenithColors.accent),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  final IllustrationType type;
  final Color color;

  _IllustrationPainter(this.type, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);

    switch (type) {
      case IllustrationType.focus:
        // Clock / Timer
        canvas.drawCircle(center, size.width * 0.4, paint);
        canvas.drawCircle(center, size.width * 0.4, strokePaint);
        canvas.drawLine(center, center + const Offset(0, -30), strokePaint);
        canvas.drawLine(center, center + const Offset(20, 0), strokePaint);
        break;
      case IllustrationType.tasks:
        // Checklist
        final rect = Rect.fromCenter(center: center, width: size.width * 0.5, height: size.height * 0.7);
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, strokePaint);
        for (var i = 1; i <= 3; i++) {
          final y = rect.top + (i * 20);
          canvas.drawLine(Offset(rect.left + 10, y), Offset(rect.right - 10, y), strokePaint);
        }
        break;
      case IllustrationType.habits:
        // Seedling
        canvas.drawCircle(center + const Offset(0, 30), 20, paint);
        final path = Path()
          ..moveTo(center.dx, center.dy + 30)
          ..quadraticBezierTo(center.dx - 20, center.dy, center.dx, center.dy - 30)
          ..quadraticBezierTo(center.dx + 20, center.dy, center.dx, center.dy + 30);
        canvas.drawPath(path, paint);
        canvas.drawPath(path, strokePaint);
        break;
      case IllustrationType.notes:
        // Quill / Paper
        final rect = Rect.fromCenter(center: center, width: size.width * 0.6, height: size.height * 0.8);
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, strokePaint);
        canvas.drawLine(center + const Offset(-10, -20), center + const Offset(20, 20), strokePaint);
        break;
      case IllustrationType.blocking:
        // Shield
        final path = Path()
          ..moveTo(center.dx, center.dy - 40)
          ..lineTo(center.dx + 30, center.dy - 30)
          ..lineTo(center.dx + 30, center.dy + 10)
          ..quadraticBezierTo(center.dx, center.dy + 40, center.dx - 30, center.dy + 10)
          ..lineTo(center.dx - 30, center.dy - 30)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, strokePaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
