import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum BevelStyle { raised, sunken }

/// Shared rounded surface for cards, chips, and compact controls.
class BevelBox extends StatelessWidget {
  const BevelBox({
    super.key,
    required this.child,
    this.color,
    this.style = BevelStyle.raised,
    this.thickness = 1,
    this.padding,
    this.radius = 12,
  });

  final Widget child;
  final Color? color;
  final BevelStyle style;
  final double thickness;
  final EdgeInsetsGeometry? padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = style == BevelStyle.sunken;

    return Container(
      padding: padding ?? EdgeInsets.all(thickness),
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        border: Border.all(
          color: selected
              ? colors.accent.withValues(alpha: 0.7)
              : colors.border,
          width: thickness,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: selected
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: child,
    );
  }
}
