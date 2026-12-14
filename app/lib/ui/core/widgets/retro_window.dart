import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'win_glyph_button.dart';

/// Shared rounded card with an optional title and functional window actions.
class RetroWindow extends StatelessWidget {
  const RetroWindow({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.onMinimize,
    this.padding = const EdgeInsets.all(16),
    this.width,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final VoidCallback? onMinimize;
  final EdgeInsetsGeometry padding;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const radius = BorderRadius.all(Radius.circular(16));

    return Container(
      width: width,
      constraints: const BoxConstraints(minWidth: 0),
      decoration: BoxDecoration(
        border: Border.all(color: colors.border),
        borderRadius: radius,
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TitleBar(title: title, onClose: onClose, onMinimize: onMinimize),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.title, this.onClose, this.onMinimize});

  final String title;
  final VoidCallback? onClose;
  final VoidCallback? onMinimize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.chrome,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.titleBar.copyWith(color: colors.ink),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onMinimize != null) ...[
            const SizedBox(width: 8),
            WinGlyphButton(
              icon: Icons.remove_rounded,
              tooltip: 'minimize',
              onTap: onMinimize,
            ),
          ],
          if (onClose != null) ...[
            const SizedBox(width: 6),
            WinGlyphButton(
              icon: Icons.close_rounded,
              tooltip: 'close',
              onTap: onClose,
            ),
          ],
        ],
      ),
    );
  }
}
