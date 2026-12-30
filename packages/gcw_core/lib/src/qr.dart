/// QR-Codes berechnen (NAV-032). Gezeichnet wird in der App.
library;

import 'package:qr/qr.dart';

/// Fehlerkorrektur: So viel des Codes darf fehlen, etwa 7, 15, 25 und 30 %.
enum QrLevel { low, medium, quartile, high }

/// Die Felder des kleinsten QR-Codes für [text], Zeile für Zeile; `true` ist
/// dunkel. Der helle Rand gehört nicht dazu.
///
/// Fehlerkorrektur L wie in der alten App: So bleiben die Felder am größten.
/// Wirft [ArgumentError], wenn [text] in keinen QR-Code passt.
List<List<bool>> qrModules(String text) =>
    qrModulesOrNull(text) ??
    (throw ArgumentError.value(
      text.length,
      'text',
      'zu lang für einen QR-Code',
    ));

/// Wie [qrModules] mit wählbarem [level]; `null`, wenn [text] nicht passt. Der
/// Code hat mindestens die Größe [version] (1 bis 40).
List<List<bool>>? qrModulesOrNull(
  String text, {
  QrLevel level = QrLevel.low,
  int version = 1,
}) {
  final QrCode code;
  try {
    code = QrCode(
      payload: QrPayload.fromString(text),
      errorCorrectLevel: switch (level) {
        QrLevel.low => QrErrorCorrectLevel.low,
        QrLevel.medium => QrErrorCorrectLevel.medium,
        QrLevel.quartile => QrErrorCorrectLevel.quartile,
        QrLevel.high => QrErrorCorrectLevel.high,
      },
      minTypeNumber: version,
    );
  } on InputTooLongException {
    return null;
  }
  final image = QrImage(code);
  final size = code.moduleCount;
  return [
    for (var y = 0; y < size; y++)
      [for (var x = 0; x < size; x++) image.isDark(y, x)],
  ];
}
