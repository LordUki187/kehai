import 'package:flutter/foundation.dart';

/// A curated board sticker with a spoken accessibility label.
@immutable
class BoardSticker {
  const BoardSticker(this.glyph, this.label);

  final String glyph;
  final String label;
}

/// The starter set offered by the sticker mini-picker.
class BoardStickerCatalog {
  const BoardStickerCatalog._();

  static const List<BoardSticker> all = [
    BoardSticker('♥︎', 'heart'),
    BoardSticker('★', 'star'),
    BoardSticker('✿', 'flower'),
    BoardSticker('✧', 'sparkle'),
    BoardSticker('☾', 'moon'),
    BoardSticker('✈', 'trip'),
    BoardSticker('☕', 'coffee'),
    BoardSticker('♪', 'music note'),
  ];
}
