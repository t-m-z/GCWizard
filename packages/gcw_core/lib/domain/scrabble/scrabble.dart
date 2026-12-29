/// Text in Scrabble-Steine zerlegen (ARC-027).
library;

import 'sets.dart';

/// Ein Stück Text mit seinem Stein; `null`: Dafür gibt es keinen Stein.
typedef TilePart = ({String text, Tile? tile});

/// Zerlegt [text] von links; der längste passende Stein gewinnt (`tlh` vor `t`).
List<TilePart> scrabbleTiles(String text, ScrabbleSet set) {
  final out = <TilePart>[];
  var i = 0;
  next:
  while (i < text.length) {
    for (var length = 3; length > 0; length--) {
      if (i + length > text.length) continue;
      final part = text.substring(i, i + length);
      final tile = set.tile(part);
      if (tile == null) continue;
      out.add((text: part, tile: tile));
      i += length;
      continue next;
    }
    // Ganze Zeichen überspringen, auch Emojis aus zwei Einheiten.
    final unknown = String.fromCharCode(text.substring(i).runes.first);
    out.add((text: unknown, tile: null));
    i += unknown.length;
  }
  return out;
}
