import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../model/game_type.dart';
import '../theme/app_theme.dart';

/// Android Brand.kt paritesi: oyun vurgu degradeleri.
(Color, Color) gameAccent(GameType type) => switch (type) {
      GameType.kut => (BrandColors.green, const Color(0xFF12A150)),
      GameType.king => (const Color(0xFF8F6B14), BrandColors.gold),
      GameType.okey101 => (const Color(0xFF0E5A6E), const Color(0xFF1B9AAA)),
      GameType.okeyClassic => (const Color(0xFF14532D), BrandColors.mint),
      GameType.batak => (const Color(0xFF3B2E6E), const Color(0xFF7C6BD9)),
      GameType.pisti => (BrandColors.tea, BrandColors.teaLight),
      GameType.tavla => (const Color(0xFF6E3B12), const Color(0xFFD98E4A)),
      GameType.custom => (const Color(0xFF5A2E6E), const Color(0xFFB06BD9)),
    };

/// Degrade, yuvarlatılmış köşeli ikon rozeti (Android GradientBadge).
class GradientBadge extends StatelessWidget {
  const GradientBadge({
    super.key,
    required this.colors,
    required this.child,
    this.size = 56,
  });
  final (Color, Color) colors;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [colors.$1, colors.$2]),
          borderRadius: BorderRadius.circular(size * 0.32),
          border: Border.all(color: Colors.white.withValues(alpha: .18)),
        ),
        child: child,
      );
}

/// Android avatarGradients: 8 degrade, krem metinle AA kontrast.
const avatarGradients = <(Color, Color)>[
  (Color(0xFF0B4A24), Color(0xFF0E7A3C)),
  (Color(0xFF6E520E), Color(0xFF8A650F)),
  (BrandColors.tea, Color(0xFFB44A1F)),
  (Color(0xFF0E5A6E), Color(0xFF14707E)),
  (Color(0xFF3B2E6E), Color(0xFF5F4FC4)),
  (Color(0xFF6E2E4A), Color(0xFFB23A6E)),
  (Color(0xFF14532D), Color(0xFF1E7A4C)),
  (Color(0xFF37474F), Color(0xFF546E7A)),
];

/// Çay bardağı logosu (Android ic_launcher_foreground, şeffaf zemin).
/// Asset yüklenemezse boş kutu yerine çetele çentikleri çizilir.
class TeaGlassLogo extends StatelessWidget {
  const TeaGlassLogo({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.asset(
          'assets/images/cetele_logo.png',
          width: size,
          height: size,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => CustomPaint(
            size: Size.square(size),
            painter: _TallyFallbackPainter(),
          ),
        ),
      );
}

class _TallyFallbackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawTallyMarks(canvas, Offset(size.width * .18, size.height * .2),
        size.width / 130, BrandColors.gold,
        stroke: 9);
  }

  @override
  bool shouldRepaint(_TallyFallbackPainter old) => false;
}

/// Çetele çentikleri: dört dik çizgi + çapraz beşinci (Android drawTallyMarks).
void drawTallyMarks(Canvas canvas, Offset origin, double scale, Color color,
    {double stroke = 7}) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = stroke * scale
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < 4; i++) {
    final x = origin.dx + i * 26 * scale;
    canvas.drawLine(
        Offset(x, origin.dy), Offset(x, origin.dy + 64 * scale), paint);
  }
  canvas.drawLine(Offset(origin.dx - 14 * scale, origin.dy + 52 * scale),
      Offset(origin.dx + 92 * scale, origin.dy + 12 * scale), paint);
}

/// Her oyun için sıfırdan çizilmiş simge (Android GameGlyph birebir port).
class GameGlyph extends StatelessWidget {
  const GameGlyph({
    super.key,
    required this.type,
    this.size = 34,
    this.tint = BrandColors.cream,
  });
  final GameType type;
  final double size;
  final Color tint;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _GameGlyphPainter(type, tint),
      );
}

class _GameGlyphPainter extends CustomPainter {
  _GameGlyphPainter(this.type, this.tint);
  final GameType type;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 48;
    Offset o(double x, double y) => Offset(x * s, y * s);
    final stroke = 3.4 * s;
    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    Paint fill(Color c) => Paint()..color = c;

    void rotated(double degrees, Offset pivot, void Function() draw) {
      canvas.save();
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(degrees * math.pi / 180);
      canvas.translate(-pivot.dx, -pivot.dy);
      draw();
      canvas.restore();
    }

    RRect rrect(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x * s, y * s, w * s, h * s), Radius.circular(r * s));

    switch (type) {
      case GameType.kut:
        rotated(-14, o(24, 24), () {
          canvas.drawRRect(
              rrect(8, 8, 24, 34, 4), line(tint.withValues(alpha: .45)));
        });
        rotated(10, o(24, 24), () {
          canvas.drawRRect(rrect(17, 7, 24, 34, 4), line(tint));
          drawTallyMarks(canvas, o(23, 17), 0.16 * s, BrandColors.gold,
              stroke: 16);
        });
      case GameType.king:
        final crown = Path()
          ..moveTo(7 * s, 36 * s)
          ..lineTo(5 * s, 16 * s)
          ..lineTo(16 * s, 26 * s)
          ..lineTo(24 * s, 11 * s)
          ..lineTo(32 * s, 26 * s)
          ..lineTo(43 * s, 16 * s)
          ..lineTo(41 * s, 36 * s)
          ..close();
        canvas.drawPath(crown, line(tint));
        canvas.drawLine(o(9, 42), o(39, 42), line(tint));
        for (final x in [5.0, 24.0, 43.0]) {
          canvas.drawCircle(o(x, 12), 2.6 * s, fill(BrandColors.gold));
        }
      case GameType.okey101:
      case GameType.okeyClassic:
        canvas.drawRRect(rrect(13, 5, 22, 38, 5), line(tint));
        canvas.drawCircle(o(24, 17), 6.5 * s, line(BrandColors.gold));
        canvas.drawCircle(o(24, 17), 2.2 * s, fill(tint));
        if (type == GameType.okey101) {
          for (final x in [18.0, 24.0, 30.0]) {
            canvas.drawCircle(o(x, 34), 1.9 * s, fill(tint));
          }
        } else {
          canvas.drawLine(o(19, 34), o(29, 34), line(tint));
        }
      case GameType.batak:
        final spade = Path()
          ..moveTo(24 * s, 5 * s)
          ..cubicTo(24 * s, 16 * s, 8 * s, 22 * s, 8 * s, 31 * s)
          ..cubicTo(8 * s, 38 * s, 15 * s, 41 * s, 20 * s, 38 * s)
          ..cubicTo(19 * s, 41 * s, 17 * s, 43 * s, 14 * s, 44 * s)
          ..lineTo(34 * s, 44 * s)
          ..cubicTo(31 * s, 43 * s, 29 * s, 41 * s, 28 * s, 38 * s)
          ..cubicTo(33 * s, 41 * s, 40 * s, 38 * s, 40 * s, 31 * s)
          ..cubicTo(40 * s, 22 * s, 24 * s, 16 * s, 24 * s, 5 * s)
          ..close();
        canvas.drawPath(spade, fill(tint));
        canvas.drawCircle(o(24, 27), 2.4 * s, fill(BrandColors.gold));
      case GameType.pisti:
        for (final (i, angle) in [-22.0, 0.0, 22.0].indexed) {
          rotated(angle, o(24, 38), () {
            canvas.drawRRect(rrect(16, 7, 16, 29, 3.5),
                line(i == 1 ? tint : tint.withValues(alpha: .55)));
          });
        }
        canvas.drawCircle(o(24, 20), 3 * s, fill(BrandColors.gold));
      case GameType.tavla:
        canvas.drawRRect(rrect(5, 9, 38, 30, 4), line(tint));
        for (final (i, x) in [11.0, 19.0, 29.0, 37.0].indexed) {
          final tri = Path();
          if (i.isEven) {
            tri
              ..moveTo((x - 3.5) * s, 11 * s)
              ..lineTo((x + 3.5) * s, 11 * s)
              ..lineTo(x * s, 24 * s);
          } else {
            tri
              ..moveTo((x - 3.5) * s, 37 * s)
              ..lineTo((x + 3.5) * s, 37 * s)
              ..lineTo(x * s, 24 * s);
          }
          tri.close();
          canvas.drawPath(tri,
              fill(i.isEven ? BrandColors.gold : tint.withValues(alpha: .7)));
        }
        canvas.drawCircle(o(24, 24), 2.4 * s, fill(tint));
      case GameType.custom:
        for (final (i, y) in [14.0, 24.0, 34.0].indexed) {
          canvas.drawLine(o(8, y), o(40, y), line(tint.withValues(alpha: .55)));
          final knobX = [30.0, 16.0, 26.0][i];
          canvas.drawCircle(o(knobX, y), 4.2 * s, fill(BrandColors.gold));
          canvas.drawCircle(o(knobX, y), 1.8 * s, fill(BrandColors.deepGreen));
        }
    }
  }

  @override
  bool shouldRepaint(_GameGlyphPainter old) =>
      old.type != type || old.tint != tint;
}
