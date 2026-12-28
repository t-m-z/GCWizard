/// QR-Codes berechnen (NAV-032). Gezeichnet wird in der App.
library;

import 'package:qr/qr.dart';

/// Die Felder des kleinsten QR-Codes für [text], Zeile für Zeile; `true` ist
/// dunkel. Der helle Rand gehört nicht dazu.
///
/// Fehlerkorrektur L wie in der alten App: So bleiben die Felder am größten.
/// Wirft [ArgumentError], wenn [text] in keinen QR-Code passt.
List<List<bool>> qrModules(String text) {
  final QrCode code;
  try {
    code = QrCode(
      payload: QrPayload.fromString(text),
      errorCorrectLevel: QrErrorCorrectLevel.low,
    );
  } on InputTooLongException {
    throw ArgumentError.value(text.length, 'text', 'zu lang für einen QR-Code');
  }
  final image = QrImage(code);
  final size = code.moduleCount;
  return [
    for (var y = 0; y < size; y++)
      [for (var x = 0; x < size; x++) image.isDark(y, x)],
  ];
}
