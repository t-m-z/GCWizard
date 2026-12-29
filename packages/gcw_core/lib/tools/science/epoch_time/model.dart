/// Unix- und Excel-Zeit: geprüfte Eingabe.
library;

final class EpochTimeModel {
  final String member;

  /// Nur beim Verschlüsseln: Datum und Uhrzeit in der Zeitzone [zone].
  final DateTime? date;

  /// Nur beim Entschlüsseln.
  final double? timestamp;

  /// ID aus `timeZones`.
  final String zone;
  const EpochTimeModel({
    required this.member,
    required this.date,
    required this.timestamp,
    required this.zone,
  });
}
