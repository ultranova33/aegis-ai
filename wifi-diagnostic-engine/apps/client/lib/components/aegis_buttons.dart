import 'package:flutter/material.dart';
import '../theme/aegis_theme.dart';

enum AegisButtonVariant { primary, secondary, danger, ghost }

class AegisButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AegisButtonVariant variant;
  final bool isLoading;
  final double? width;

  const AegisButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AegisButtonVariant.primary,
    this.isLoading = false,
    this.width,
  });

  @override
  State<AegisButton> createState() => _AegisButtonState();
}

class _AegisButtonState extends State<AegisButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide border;
    List<BoxShadow>? shadows;

    switch (widget.variant) {
      case AegisButtonVariant.primary:
        bg = _isHovered ? const Color(0xFF3B82F6) : const Color(0xFF2563EB); // Flat #2563EB solid primary background
        fg = Colors.white;
        border = BorderSide.none;
        shadows = _isHovered
            ? [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            : null;
        break;
      case AegisButtonVariant.secondary:
        bg = _isHovered ? const Color(0xFF334155) : const Color(0xFF1E293B); // Dark surface #1E293B
        fg = const Color(0xFFE2E8F0);
        border = const BorderSide(color: Color(0xFF334155), width: 1.0); // Border 1px solid #334155
        break;
      case AegisButtonVariant.danger:
        bg = _isHovered ? const Color(0xFF7F1D1D).withValues(alpha: 0.5) : const Color(0xFF1E293B);
        fg = const Color(0xFFF87171);
        border = const BorderSide(color: Color(0xFF7F1D1D), width: 1.0);
        shadows = _isHovered
            ? [
                BoxShadow(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                  blurRadius: 8,
                )
              ]
            : null;
        break;
      case AegisButtonVariant.ghost:
        bg = _isHovered ? const Color(0xFF1E293B) : Colors.transparent;
        fg = _isHovered ? AegisColors.textPrimary : AegisColors.textSecondary;
        border = BorderSide.none;
        break;
    }

    final childWidget = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          ),
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 15, color: fg),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w600,
            fontSize: 13,
            letterSpacing: -0.1,
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.isLoading || widget.onPressed == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered && !widget.isLoading && widget.onPressed != null ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.width,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: border.style != BorderStyle.none
                ? Border.fromBorderSide(border)
                : null,
            boxShadow: shadows,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.isLoading ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: childWidget,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

