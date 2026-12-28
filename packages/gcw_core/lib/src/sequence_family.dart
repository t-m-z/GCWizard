/// Vertrag der Familie „Zahlenfolgen“ (TOOL-013, EXT-014, EXT-037, T4).
///
/// Ein Mitglied ist **nur** eine Funktion „Position n → Wert“. Die beiden
/// Abfragen „n-te Zahl“ und „Vorkommen suchen“ stehen einmal hier und gelten
/// damit automatisch für jede Folge. Eine neue Folge ist eine Zeile Daten in
/// `members_data.dart` plus eine Funktion in `members.dart` – kein neuer Fall
/// in einem `switch` (Open/Closed).
library;

/// Wert an Position `n` (0-basiert). Große Folgen dürfen eine Liste als Asset
/// laden statt zu rechnen (EXT-026).
typedef SequenceFunction = num Function(int n);

/// Erste Position, an der [sequence] den Wert [value] hat, sonst `null`.
///
/// Voraussetzung: Die Folge steigt monoton (gilt für alle Demo-Folgen). Die
/// Suche bricht ab, sobald der Wert überschritten ist oder [limit] erreicht ist.
int? findInSequence(SequenceFunction sequence, num value, {int limit = 10000}) {
  for (var n = 0; n < limit; n++) {
    final current = sequence(n);
    if (current == value) return n;
    if (current > value) return null;
  }
  return null;
}
