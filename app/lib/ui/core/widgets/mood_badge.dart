import 'package:flutter/material.dart';

import '../../../domain/models/mood.dart';
import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Icon and text for a mood, with an explicit empty state.
class MoodBadge extends StatelessWidget {
  const MoodBadge({
    super.key,
    required this.mood,
    this.size = 20,
    this.textStyle,
    this.showLabel = true,
    this.shadows,
  });

  final Mood? mood;
  final double size;
  final TextStyle? textStyle;
  final bool showLabel;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mood = this.mood;
    final color = mood?.colorOf(colors) ?? colors.mutedInk;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          mood?.icon ?? Icons.hourglass_empty_rounded,
          size: size,
          color: color,
          shadows: shadows,
        ),
        if (showLabel) ...[
          SizedBox(width: size * 0.35),
          Text(
            mood?.label ?? AppStrings.moodUnavailable,
            style: (textStyle ?? AppTextStyles.body2).copyWith(
              color: color,
              shadows: shadows,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
