import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

/// Custom vector PRANARAKT emblem: blood drop containing a subtle heart/pulse line.
class PranaLogo extends StatelessWidget {
  const PranaLogo({
    super.key,
    this.size = 56,
    this.inverted = false,
  });

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PranaLogoPainter(inverted: inverted),
      ),
    );
  }
}

class _PranaLogoPainter extends CustomPainter {
  _PranaLogoPainter({required this.inverted});
  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final dropPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: inverted
            ? [AppColors.white, const Color(0xFFFFEBEE)]
            : [AppColors.primaryRedBright, AppColors.darkRed],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Teardrop / blood drop path
    final dropPath = Path()
      ..moveTo(w * 0.5, h * 0.06)
      ..cubicTo(
        w * 0.85,
        h * 0.42,
        w * 0.90,
        h * 0.64,
        w * 0.84,
        h * 0.77,
      )
      ..cubicTo(
        w * 0.76,
        h * 0.92,
        w * 0.63,
        h * 0.95,
        w * 0.50,
        h * 0.95,
      )
      ..cubicTo(
        w * 0.37,
        h * 0.95,
        w * 0.24,
        h * 0.92,
        w * 0.16,
        h * 0.77,
      )
      ..cubicTo(
        w * 0.10,
        h * 0.64,
        w * 0.15,
        h * 0.42,
        w * 0.5,
        h * 0.06,
      )
      ..close();

    canvas.drawShadow(dropPath, Colors.black.withValues(alpha: 0.22), 4, false);
    canvas.drawPath(dropPath, dropPaint);

    // Heartbeat / pulse line inside the drop
    final pulsePaint = Paint()
      ..color = inverted ? AppColors.primaryRed : AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.065).clamp(2.0, 5.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pulse = Path()
      ..moveTo(w * 0.25, h * 0.63)
      ..lineTo(w * 0.38, h * 0.63)
      ..lineTo(w * 0.45, h * 0.47)
      ..lineTo(w * 0.53, h * 0.75)
      ..lineTo(w * 0.60, h * 0.58)
      ..lineTo(w * 0.65, h * 0.63)
      ..lineTo(w * 0.75, h * 0.63);

    canvas.drawPath(pulse, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant _PranaLogoPainter oldDelegate) =>
      oldDelegate.inverted != inverted;
}
