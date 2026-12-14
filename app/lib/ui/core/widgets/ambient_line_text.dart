import 'package:flutter/material.dart';

import '../../../domain/models/ambient_line.dart';
import 'marquee_text.dart';

/// Ambient copy with a Material music icon instead of a Unicode glyph.
class AmbientLineText extends StatelessWidget {
  const AmbientLineText({
    super.key,
    required this.line,
    required this.style,
    this.marquee = false,
  });

  final AmbientLine line;
  final TextStyle style;
  final bool marquee;

  @override
  Widget build(BuildContext context) {
    final text = line.text.startsWith('♪ ')
        ? line.text.substring(2)
        : line.text;

    Widget content() => marquee
        ? MarqueeText(text: text, style: style)
        : Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );

    if (line.kind != AmbientLineKind.nowPlaying) return content();
    return Row(
      children: [
        Icon(
          Icons.music_note_rounded,
          size: style.fontSize ?? 14,
          color: style.color,
        ),
        const SizedBox(width: 4),
        Expanded(child: content()),
      ],
    );
  }
}
