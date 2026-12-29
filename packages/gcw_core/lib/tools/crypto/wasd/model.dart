/// Ziffern mit Steuertasten zeichnen: geprüfte Eingabe.
library;

import '../../../src/result.dart';

/// Vier oder acht Tasten: oben, links, unten, rechts, dann schräg nach links
/// oben, rechts oben, links unten und rechts unten.
const wasdKeySets = {
  'cursors': '↑←↓→↖↗↙↘',
  'nwse': 'NWSE',
  'nwso': 'NWSO',
  'arrows': '^<v>',
  'wasd': 'WASDQEYX',
  'uldr': 'ULDR',
  'olur': 'OLUR',
  'esdf': 'ESDFWRXC',
  'wqse': 'WQSE',
  'ijmk': 'IJMK',
  'vlzr': 'VLZR',
  'numeric': '84267913',
};

typedef WasdModel = ({String input, String keySet, String ownKeys, int? seed});

Result<List<String>> wasdKeysOf(WasdModel model) {
  final own = model.keySet == 'custom';
  final keys = [
    for (final rune
        in (own
                ? model.ownKeys.replaceAll(RegExp(r'\s'), '')
                : wasdKeySets[model.keySet]!)
            .runes)
      String.fromCharCode(rune),
  ];
  final different = keys.map((key) => key.toUpperCase()).toSet().length;
  return different == keys.length && (different == 4 || different == 8)
      ? Ok(keys)
      : const Err(
          AppException('error_wasd_keys', fields: {'field': 'own_keys'}),
        );
}
