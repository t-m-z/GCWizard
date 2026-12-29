/// Erweiterungspunkt „Konstanten“ (EXT-039, ADR-0042).
///
/// Physikalische und mathematische Konstanten sind im Bestand zwei Tools mit
/// je einer großen `Map` (`physical_constants`, `mathematical_constants`). Im
/// Neubau ist eine Konstante ein **Datensatz** in einer Beitragsdatei
/// `contrib/constants.dart`. Der Generator sammelt alle Beiträge in
/// `constants`; das Tool „Konstanten“ zeigt sie als Familie. Ein anderes Tool
/// (z. B. „Irrationale Zahlen“) kann eigene Konstanten beisteuern, ohne das
/// Konstanten-Tool anzufassen.
library;

/// Eine Konstante. `value` ist Text, damit keine Stelle durch `double`
/// verloren geht (z. B. „6.022 140 76 × 10^23“).
final class ConstantInfo {
  final String key;
  final String labelKey;

  /// Gruppe zur Anzeige (z. B. `physical`, `mathematical`).
  final String group;
  final String symbol;
  final String value;
  final String unit;

  /// Standardunsicherheit in derselben Schreibweise wie [value]; leer, wenn
  /// der Wert genau ist.
  final String uncertainty;

  /// Weitere Namen als Textschlüssel.
  final List<String> nameKeys;
  const ConstantInfo(
    this.key,
    this.labelKey, {
    required this.group,
    required this.symbol,
    required this.value,
    this.unit = '',
    this.uncertainty = '',
    this.nameKeys = const [],
  });
}
