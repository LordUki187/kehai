import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/strings/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/bevel_box.dart';
import '../../core/widgets/pixel_button.dart';
import '../../core/widgets/retro_window.dart';
import 'doodle_canvas.dart';
import 'doodle_canvas_state.dart';
import 'doodle_png_export.dart';

const _defaultDoodleColor = Color(0xFF362D3B);

/// Shows the RetroWindow-styled "draw something for them ♡" canvas dialog.
///
/// [onSend] does the actual upload — the dialog only knows how to turn
/// strokes into PNG bytes and await the result, so the repository call
/// (and the couple/author ids it needs) stays with whoever opens this,
/// per the app's dumb-view/smart-viewmodel split.
Future<void> showDoodleCanvasDialog(
  BuildContext context, {
  required Future<void> Function(Uint8List pngBytes) onSend,
}) async {
  final sent = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: _DoodleCanvasDialogContent(onSend: onSend),
    ),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.doodleSent)));
  }
}

class _DoodleCanvasDialogContent extends StatefulWidget {
  const _DoodleCanvasDialogContent({required this.onSend});

  final Future<void> Function(Uint8List pngBytes) onSend;

  @override
  State<_DoodleCanvasDialogContent> createState() =>
      _DoodleCanvasDialogContentState();
}

class _DoodleCanvasDialogContentState
    extends State<_DoodleCanvasDialogContent> {
  static const _brushSmall = 4.0;
  static const _brushMedium = 8.0;
  static const _brushLarge = 16.0;

  late final DoodleCanvasState _state = DoodleCanvasState(
    color: _defaultDoodleColor,
    brushWidth: _brushSmall,
  );

  bool _uploading = false;
  String? _error;

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _uploading = true;
      _error = null;
    });
    try {
      final png = await renderStrokesToPng(_state.strokes);
      await widget.onSend(png);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _error = AppStrings.doodleSendFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final swatches = <({Color color, String label})>[
      (color: _defaultDoodleColor, label: 'deep plum'),
      (color: colors.accent, label: 'dusty rose'),
      (color: const Color(0xFFA64F70), label: 'dark rose'),
      (color: colors.accent2, label: 'lavender'),
      (color: colors.warn, label: 'warm red'),
      (color: colors.mint, label: 'mint'),
      (color: const Color(0xFF417A64), label: 'forest'),
      (color: colors.sky, label: 'sky'),
      (color: const Color(0xFF46749C), label: 'ocean'),
      (color: const Color(0xFFD88F6A), label: 'peach'),
      (color: const Color(0xFFC39A3B), label: 'golden yellow'),
      (color: colors.ink, label: 'paper white'),
    ];
    final brushes = <({double width, double diameter, String tooltip})>[
      (width: _brushSmall, diameter: 4, tooltip: AppStrings.brushSmallTooltip),
      (
        width: _brushMedium,
        diameter: 8,
        tooltip: AppStrings.brushMediumTooltip,
      ),
      (width: _brushLarge, diameter: 16, tooltip: AppStrings.brushLargeTooltip),
    ];

    return RetroWindow(
      title: AppStrings.doodleDialogTitle,
      onClose: _uploading ? null : () => Navigator.of(context).pop(),
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: BevelBox(
                style: BevelStyle.sunken,
                padding: EdgeInsets.zero,
                child: DoodleCanvas(state: _state),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final swatch in swatches)
                  _ColorSwatch(
                    key: Key('doodle-color-${swatch.label}'),
                    color: swatch.color,
                    label: swatch.label,
                    selected: _state.color == swatch.color,
                    onTap: () => _state.setColor(swatch.color),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  AppStrings.doodleBrushSizeLabel,
                  style: AppTextStyles.caption.copyWith(color: colors.mutedInk),
                ),
                const Spacer(),
                for (final brush in brushes) ...[
                  _BrushDot(
                    key: Key('doodle-brush-${brush.width.toInt()}'),
                    diameter: brush.diameter,
                    tooltip: brush.tooltip,
                    selected: _state.brushWidth == brush.width,
                    color: colors.ink,
                    onTap: () => _state.setBrushWidth(brush.width),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                PixelButton(
                  label: AppStrings.doodleUndo,
                  onPressed: (_state.canUndo && !_uploading)
                      ? _state.undo
                      : null,
                ),
                const SizedBox(width: 8),
                PixelButton(
                  label: AppStrings.doodleClear,
                  onPressed: (!_state.isEmpty && !_uploading)
                      ? _state.clear
                      : null,
                ),
                const Spacer(),
                PixelButton(
                  primary: true,
                  label: _uploading
                      ? AppStrings.doodleSending
                      : AppStrings.doodleSend,
                  onPressed: (_uploading || _state.isEmpty) ? null : _submit,
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: AppTextStyles.caption.copyWith(color: colors.warn),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : _defaultDoodleColor;
    return Tooltip(
      message: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Semantics(
            button: true,
            selected: selected,
            label: label,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: BevelBox(
                  color: color,
                  style: selected ? BevelStyle.sunken : BevelStyle.raised,
                  thickness: selected ? 2 : 1,
                  padding: const EdgeInsets.all(4),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: selected
                        ? Icon(Icons.check_rounded, size: 18, color: checkColor)
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrushDot extends StatelessWidget {
  const _BrushDot({
    super.key,
    required this.diameter,
    required this.tooltip,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final double diameter;
  final String tooltip;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Semantics(
            button: true,
            selected: selected,
            label: tooltip,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: BevelBox(
                  color: selected ? colors.chrome : colors.surface,
                  style: selected ? BevelStyle.sunken : BevelStyle.raised,
                  padding: const EdgeInsets.all(6),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Center(
                      child: Container(
                        width: diameter,
                        height: diameter,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
