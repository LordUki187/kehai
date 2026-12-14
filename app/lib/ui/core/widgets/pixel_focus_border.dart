import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Draws a clear rounded outline around keyboard-focused controls.
class PixelFocusBorder extends StatelessWidget {
  const PixelFocusBorder({
    super.key,
    required this.focused,
    required this.child,
  });

  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!focused) return child;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.accent, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
