/// Listen benannter Farben durchsuchen (ARC-027).
library;

import '../../src/output.dart';
import '../../src/result.dart';
import 'color_spaces.dart';
import 'colors.dart';

/// Eine Farbe einer Liste. [nameKey] ist der Textschlüssel des Namens, falls er
/// übersetzt ist; [search] sind weitere Wörter, unter denen man sie findet.
typedef NamedColor = ({String code, int color, String? nameKey, String search});

/// So viele ähnliche Farben werden gezeigt.
const similarColorCount = 10;

/// Sucht [text] in [colors]: Ist es ein Farbwert (`#FF8000` oder `255, 128, 0`),
/// kommen die ähnlichsten Farben, sonst alle mit dem Text in Nummer oder Namen.
Result<ToolOutput> searchColors(String text, List<NamedColor> colors) {
  final query = _normalized(text);
  final color = text.contains('#') || readColorNumbers(text, 3) != null
      ? readColor('rgb', text, field: 'search')
      : null;
  if (color case Err(:final error)) return Err(error);
  if (color case Ok(:final value)) return Ok(_similar(value.rounded, colors));
  final found = [
    for (final entry in colors)
      if (_normalized('${entry.code} ${entry.search}').contains(query)) entry,
  ];
  if (found.isNotEmpty) return Ok(_table('colors.found', found));
  // Erst jetzt, denn `facade` könnte auch ein Name sein.
  final hex = readHexColor(text);
  return hex != null
      ? Ok(_similar(hex, colors))
      : const Err(
          AppException('error_color_not_found', fields: {'field': 'search'}),
        );
}

String _normalized(String text) =>
    text.toLowerCase().replaceAll(RegExp(r"[\s'-]"), '');

RgbColor _rgb(int color) =>
    RgbColor(color ~/ 0x10000, color ~/ 0x100 % 0x100, color % 0x100);

ToolOutput _similar(RgbColor wanted, List<NamedColor> colors) {
  int distance(NamedColor entry) {
    final color = _rgb(entry.color);
    final red = color.red - wanted.red;
    final green = color.green - wanted.green;
    final blue = color.blue - wanted.blue;
    return red * red + green * green + blue * blue;
  }

  // Bei gleichem Abstand bleibt die Reihenfolge der Liste.
  final sorted = [...colors.indexed]
    ..sort((a, b) {
      final difference = distance(a.$2).compareTo(distance(b.$2));
      return difference != 0 ? difference : a.$1.compareTo(b.$1);
    });
  return _table('colors.similar', [
    for (final (_, entry) in sorted.take(similarColorCount)) entry,
  ]);
}

SectionsOutput _table(String labelKey, List<NamedColor> colors) {
  final named = colors.first.nameKey != null;
  return SectionsOutput([
    (
      labelKey: labelKey,
      output: TableOutput(
        ['colors.code', if (named) 'colors.name', 'colors.color'],
        [
          for (final (:code, :color, :nameKey, search: _) in colors)
            [code, ?nameKey, _rgb(color).hex],
        ],
        translatedColumns: {if (named) 1},
        colorColumns: {if (named) 2 else 1},
        sortTranslated: false,
      ),
    ),
  ]);
}
