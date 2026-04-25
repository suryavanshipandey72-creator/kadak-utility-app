import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class NeonButton extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final Widget? child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final Color? textColor;
  final double? fontSize;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool filled;
  final FontWeight fontWeight;

  const NeonButton({
    super.key,
    this.label,
    this.icon,
    this.child,
    this.onTap,
    this.onLongPress,
    required this.color,
    this.textColor,
    this.fontSize,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.filled = false,
    this.fontWeight = FontWeight.w600,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 90));
    _scale = Tween<double>(begin: 1.0, end: 0.92)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _ctrl.forward();
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress != null
          ? () {
              HapticFeedback.mediumImpact();
              widget.onLongPress!();
            }
          : null,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: widget.filled
                ? LinearGradient(
                    colors: [widget.color, widget.color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      widget.color.withOpacity(0.22),
                      widget.color.withOpacity(0.07),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: widget.color.withOpacity(widget.filled ? 0.0 : 0.45),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.18),
                blurRadius: 14,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Center(
            child: widget.child ??
                (widget.icon != null
                    ? Icon(
                        widget.icon,
                        color: widget.textColor ?? widget.color,
                        size: widget.fontSize ?? 22,
                      )
                    : Text(
                        widget.label ?? '',
                        style: GoogleFonts.spaceGrotesk(
                          color:
                              widget.textColor ?? Colors.white,
                          fontSize: widget.fontSize ?? 19,
                          fontWeight: widget.fontWeight,
                        ),
                        textAlign: TextAlign.center,
                      )),
          ),
        ),
      ),
    );
  }
}
