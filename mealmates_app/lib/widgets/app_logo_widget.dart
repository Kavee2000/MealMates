// =============================================================================
// APP LOGO WIDGET - CUSTOM FORK AND KNIFE LOGO
// =============================================================================
// This widget creates the custom MealMates app logo with fork and knife
// in a green theme, matching the app's color scheme.
//
// KEY FEATURES:
// - Green-themed circular logo
// - Fork and knife utensils design
// - Scalable vector-based rendering
// - Consistent with app branding
// =============================================================================

import 'package:flutter/material.dart';
import '../config/colors.dart';

class AppLogoWidget extends StatelessWidget {
  final double size;
  final bool showBackground;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AppLogoWidget({
    super.key,
    this.size = 100.0,
    this.showBackground = true,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showBackground
          ? BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  backgroundColor ?? AppColors.primary,
                  backgroundColor ?? AppColors.primaryDark,
                ],
                stops: const [0.0, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: (backgroundColor ?? AppColors.primary).withOpacity(
                    0.3,
                  ),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : null,
      child: CustomPaint(
        painter: ForkKnifeLogoPainter(
          foregroundColor: foregroundColor ?? Colors.white,
        ),
        size: Size(size, size),
      ),
    );
  }
}

class ForkKnifeLogoPainter extends CustomPainter {
  final Color foregroundColor;

  ForkKnifeLogoPainter({required this.foregroundColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Draw fork
    _drawFork(canvas, center, radius, paint, strokePaint);

    // Draw knife
    _drawKnife(canvas, center, radius, paint, strokePaint);

    // Draw decorative circles
    _drawDecorativeElements(canvas, center, radius, strokePaint);
  }

  void _drawFork(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
    Paint strokePaint,
  ) {
    final forkCenter = Offset(center.dx - radius * 0.3, center.dy);
    final forkSize = radius * 0.6;

    // Fork handle
    final handleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(forkCenter.dx, forkCenter.dy + forkSize * 0.3),
        width: forkSize * 0.15,
        height: forkSize * 0.6,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(handleRect, paint);

    // Fork prongs
    final prongWidth = forkSize * 0.08;
    final prongHeight = forkSize * 0.25;
    final prongSpacing = forkSize * 0.12;

    for (int i = 0; i < 3; i++) {
      final prongRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            forkCenter.dx - prongSpacing + (i * prongSpacing),
            forkCenter.dy - forkSize * 0.2,
          ),
          width: prongWidth,
          height: prongHeight,
        ),
        const Radius.circular(2),
      );
      canvas.drawRRect(prongRect, paint);
    }

    // Fork base
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(forkCenter.dx, forkCenter.dy + forkSize * 0.1),
        width: forkSize * 0.4,
        height: forkSize * 0.1,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(baseRect, paint);
  }

  void _drawKnife(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
    Paint strokePaint,
  ) {
    final knifeCenter = Offset(center.dx + radius * 0.3, center.dy);
    final knifeSize = radius * 0.6;

    // Knife handle
    final handleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(knifeCenter.dx, knifeCenter.dy + knifeSize * 0.3),
        width: knifeSize * 0.15,
        height: knifeSize * 0.6,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(handleRect, paint);

    // Knife blade
    final bladePath = Path()
      ..moveTo(
        knifeCenter.dx - knifeSize * 0.4,
        knifeCenter.dy - knifeSize * 0.2,
      )
      ..lineTo(
        knifeCenter.dx + knifeSize * 0.15,
        knifeCenter.dy - knifeSize * 0.2,
      )
      ..lineTo(
        knifeCenter.dx + knifeSize * 0.15,
        knifeCenter.dy + knifeSize * 0.2,
      )
      ..lineTo(
        knifeCenter.dx - knifeSize * 0.4,
        knifeCenter.dy + knifeSize * 0.2,
      )
      ..close();
    canvas.drawPath(bladePath, paint);

    // Knife blade edge (darker line)
    final edgePath = Path()
      ..moveTo(
        knifeCenter.dx - knifeSize * 0.4,
        knifeCenter.dy - knifeSize * 0.2,
      )
      ..lineTo(
        knifeCenter.dx - knifeSize * 0.1,
        knifeCenter.dy - knifeSize * 0.1,
      )
      ..lineTo(
        knifeCenter.dx + knifeSize * 0.15,
        knifeCenter.dy - knifeSize * 0.1,
      )
      ..lineTo(
        knifeCenter.dx + knifeSize * 0.15,
        knifeCenter.dy - knifeSize * 0.2,
      );
    canvas.drawPath(edgePath, strokePaint);
  }

  void _drawDecorativeElements(
    Canvas canvas,
    Offset center,
    double radius,
    Paint strokePaint,
  ) {
    // Outer decorative circle
    canvas.drawCircle(center, radius * 0.8, strokePaint);

    // Inner decorative circle
    final innerPaint = Paint()
      ..color = foregroundColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius * 0.7, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// LOGO GENERATOR FOR APP ICON
// =============================================================================
// This widget can be used to generate a high-resolution image of the logo
// for use as an app icon

class LogoGenerator extends StatelessWidget {
  const LogoGenerator({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLogoWidget(size: 200),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // This can be used to generate the logo image
                // for app icon purposes
              },
              child: const Text('Generate Logo'),
            ),
          ],
        ),
      ),
    );
  }
}
