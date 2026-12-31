import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RepaintBoundary(
      child: CustomPaint(
        painter: _BrandBackgroundPainter(isDark: isDark),
        child: child,
      ),
    );
  }
}

class _BrandBackgroundPainter extends CustomPainter {
  const _BrandBackgroundPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = isDark ? BrandColors.night : const Color(0xFFF7F3E8);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF0A2E18), BrandColors.night, BrandColors.night]
              : const [Color(0xFFEAF3E2), Color(0xFFF7F3E8), Color(0xFFF7F3E8)],
        ).createShader(rect),
    );

    canvas.drawCircle(
      Offset(size.width * 1.02, size.height * 0.02),
      size.width * 0.85,
      Paint()
        ..shader = RadialGradient(
          colors: [
            BrandColors.gold.withValues(alpha: isDark ? 0.20 : 0.28),
            base.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 1.02, size.height * 0.02),
            radius: size.width * 0.85,
          ),
        ),
    );
    canvas.drawCircle(
      Offset(size.width * -0.05, size.height * 0.95),
      size.width * 0.9,
      Paint()
        ..shader = RadialGradient(
          colors: [
            BrandColors.green.withValues(alpha: isDark ? 0.35 : 0.18),
            base.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * -0.05, size.height * 0.95),
            radius: size.width * 0.9,
          ),
        ),
    );

    _drawTallyMarks(canvas, size);
  }

  void _drawTallyMarks(Canvas canvas, Size size) {
    final color = BrandColors.cream.withValues(alpha: isDark ? 0.07 : 0.10);
    final scale = size.width / 520;
    final origin = Offset(size.width * 0.06, size.height * 0.88);
    final strokeWidth = 7 * scale;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (var index = 0; index < 4; index++) {
      final x = origin.dx + index * 26 * scale;
      canvas.drawLine(
        Offset(x, origin.dy),
        Offset(x, origin.dy + 64 * scale),
        paint,
      );
    }
    canvas.drawLine(
      Offset(origin.dx - 14 * scale, origin.dy + 52 * scale),
      Offset(origin.dx + 92 * scale, origin.dy + 12 * scale),
      paint,
    );
  }

  @override
  bool shouldRepaint(_BrandBackgroundPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
