import 'package:flutter/material.dart';

class StatusOrb extends StatelessWidget {
  final Color color;
  final double size;
  final bool animate;

  const StatusOrb({
    super.key,
    required this.color,
    this.size = 14.0,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 1.6,
      height: size * 1.6,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.0),
      ),
      child: Container(
        width: size * 0.7,
        height: size * 0.7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

