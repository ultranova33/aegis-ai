import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';

class AegisCanvasBackground extends StatelessWidget {
  final Widget child;
  final bool showRadialGlow;

  const AegisCanvasBackground({
    super.key,
    required this.child,
    this.showRadialGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Solid Deep Slate Base (#0B0F17)
        Positioned.fill(
          child: Container(color: AegisColors.background),
        ),

        // Optional Subtle Radial Glow
        if (showRadialGlow)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    AegisColors.accentPrimary.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
            ),
          ),

        // Technical Subdued Slate Grid Background
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _GridPainter(),
            ),
          ),
        ),

        // Main Content
        child,
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.18)
      ..strokeWidth = 0.5;

    const step = 48.0;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

