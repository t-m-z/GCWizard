/// Schnittstelle für **bildproduzierende Symboltabellen** (ADR-0051, BODY-014).
///
/// Der Kern liefert nur Daten: `SymbolEntry` (Code, Name, optionale
/// Bild-Referenz) und textbasierte Haken (`encodeHook`, `sortHook`). Wer aus
/// der Symbolfolge ein **Bild** machen will (Farbwaben, Flaggenband, …),
/// schreibt hier in der UI-Schicht einen Maler. Er liegt als `painter.dart`
/// im App-Ordner des Tools und wird, wie die View, über die generierte,
/// deferred `custom_views.g.dart` per Tool-ID gefunden. Für den Server gibt
/// es keinen Weg: Symboltabellen bleiben `omitted` (ADR-0030).
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

/// Was ein Maler bekommt: die Symbolfolge (nach `encodeHook`), die Konfiguration
/// der Tabelle, die Sprache und bei Bild-Tabellen die Bilder. Bewusst schmal (ISP).
final class SymbolPaintRequest {
  const SymbolPaintRequest({
    required this.symbols,
    required this.config,
    required this.locale,
    this.images = const {},
  });

  /// Die zu zeichnende Folge, in Reihenfolge des Eingabetextes.
  final List<SymbolEntry> symbols;

  /// `SymbolTableBody.config` (z. B. `case_sensitive`).
  final Map<String, Object?> config;
  final String locale;

  /// `SymbolEntry.image` → Bilddaten; siehe [SymbolPainterBuilder.ownImages].
  final Map<String, Uint8List> images;
}

/// Ein Maler für eine Symboltabelle. `null` heißt „kein Bild“: Die Ansicht
/// zeigt dann nur die Textcodes.
abstract class SymbolPainterBuilder {
  const SymbolPainterBuilder();

  /// `true`: Zum Zeichnen gibt es eigene Bilder mit denselben Dateinamen, im
  /// ZIP `<tabelle>_encryption.zip` neben dem Bild-ZIP der Tabelle.
  bool get ownImages => false;

  /// Das Bild zur Symbolfolge. Es MUSS eine Textalternative anbieten
  /// (`Semantics`), die Codes bleiben zusätzlich als Text sichtbar.
  Widget? build(BuildContext context, SymbolPaintRequest request);
}
