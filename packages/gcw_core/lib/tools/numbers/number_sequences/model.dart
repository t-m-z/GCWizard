/// Zahlenfolge: Modell (Mitglied, Abfrageart, Position oder gesuchter Wert).
library;

/// Abfrageart. Ein `enum` statt String: Der `switch` in `run.dart` muss beide
/// Fälle behandeln, sonst meldet der Compiler einen Fehler.
enum SequenceQuery { nth, find }

final class NumberSequenceModel {
  final String memberId;
  final SequenceQuery query;
  final int index;
  final int value;
  const NumberSequenceModel({
    required this.memberId,
    required this.query,
    required this.index,
    required this.value,
  });
}
