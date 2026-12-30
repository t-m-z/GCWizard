/// Ziffern mit Steuertasten zeichnen: geprüfte Eingabe.
library;

import '../../../domain/stroke_codes/wasd.dart';
import '../../../src/result.dart';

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
