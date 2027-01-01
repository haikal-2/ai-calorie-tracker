import 'package:material_ui/material_ui.dart';

/// Vector brand mark matching `android/app/src/main/res/drawable/ic_splash_logo.xml`
/// so the transition from Android's native splash screen to Flutter is seamless.
class BrandLogoMark extends StatelessWidget {
  final double size;

  const BrandLogoMark({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BrandLogoPainter()),
    );
  }
}

class _BrandLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 144.0;
    canvas.save();
    canvas.scale(s, s);

    // Emerald circle background
    final bgPaint = Paint()..color = const Color(0xFF149B63);
    canvas.drawCircle(const Offset(72, 72), 72, bgPaint);

    // Inner emblem coordinates mapped to 108x108 centered inside 144x144
    canvas.translate(8.28, 8.28);
    canvas.scale(1.18, 1.18);

    final whitePaint = Paint()..color = Colors.white;
    final softLeafPaint = Paint()..color = const Color(0xFFE6F9F0);

    // Bowl rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 55.5, 52, 4),
        const Radius.circular(2),
      ),
      whitePaint,
    );

    // Bowl body
    final bowlPath = Path()
      ..moveTo(32, 59)
      ..lineTo(76, 59)
      ..cubicTo(75, 70.5, 65.5, 78, 54, 78)
      ..cubicTo(42.5, 78, 33, 70.5, 32, 59)
      ..close();
    canvas.drawPath(bowlPath, whitePaint);

    // Bowl foot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(43.4, 77.5, 21.2, 3.5),
        const Radius.circular(1.7),
      ),
      whitePaint,
    );

    // Main leaf (right)
    final mainLeaf = Path()
      ..moveTo(51, 53.5)
      ..cubicTo(51.5, 41, 59.5, 33.5, 70.5, 33.5)
      ..cubicTo(69.5, 44.5, 62.5, 52.5, 51, 53.5)
      ..close();
    canvas.drawPath(mainLeaf, whitePaint);

    // Secondary leaf (left accent)
    final leftLeaf = Path()
      ..moveTo(49.5, 53.5)
      ..cubicTo(41, 51.5, 36.5, 46, 36.5, 38.5)
      ..cubicTo(44, 39, 49, 44.5, 49.5, 53.5)
      ..close();
    canvas.drawPath(leftLeaf, softLeafPaint);

    // AI 4-point sparkle star
    final star = Path()
      ..moveTo(71.5, 27.5)
      ..lineTo(73.6, 33.4)
      ..lineTo(79.5, 35.5)
      ..lineTo(73.6, 37.6)
      ..lineTo(71.5, 43.5)
      ..lineTo(69.4, 37.6)
      ..lineTo(63.5, 35.5)
      ..lineTo(69.4, 33.4)
      ..close();
    canvas.drawPath(star, whitePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
