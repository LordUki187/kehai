import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'bevel_box.dart';

/// Compact icon control shared by the desktop and card title bars.
class WinGlyphButton extends StatelessWidget {
  const WinGlyphButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.active = false,
    this.padding = const EdgeInsets.all(4),
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: onTap != null,
        toggled: active,
        label: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: MouseRegion(
            cursor: onTap != null
                ? SystemMouseCursors.click
                : MouseCursor.defer,
            child: BevelBox(
              color: active ? colors.accent : colors.surface,
              style: active ? BevelStyle.sunken : BevelStyle.raised,
              padding: padding,
              radius: 8,
              child: Icon(
                icon,
                size: 16,
                color: active ? colors.bg : colors.mutedInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
