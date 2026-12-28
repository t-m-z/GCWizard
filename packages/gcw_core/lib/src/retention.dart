/// Aufräumregel für Verlauf und App-Zwischenablage (reines Dart, kein Flutter).
///
/// Zwei Kriterien, beide mit `0 = aus`:
/// - `days`: ein Eintrag, der älter als `days` Tage ist, fällt weg;
/// - `entries`: ein Eintrag, der nicht unter den neuesten `entries` ist, fällt weg.
/// Beide zusammen: Es genügt, **eines** zu verletzen.
///
/// ANNAHME (offene Frage an die Maintainer): Standardwerte Verlauf 30 Tage /
/// 0 Einträge, Zwischenablage 7 Tage / 0 Einträge. Sie stehen in der App
/// (`retention_settings.dart`), nicht hier: Die Regel kennt keine Voreinstellung.
library;

/// Liefert die Einträge aus [items], die nach der Regel zu entfernen sind
/// (in der Reihenfolge von [items]).
///
/// - [timeOf] gibt den Zeitstempel eines Eintrags.
/// - [now] ist die Uhr als Parameter (Tests setzen sie fest).
/// - „Älter“ heißt: Zeitstempel liegt **vor** `now − days`. Genau auf der Grenze
///   bleibt der Eintrag.
/// - „Neueste“ zählt nach Zeitstempel. Bei gleichem Zeitstempel gilt die
///   Listenreihenfolge (früher in der Liste = neuer, die Listen sind
///   „neueste zuerst“). Die Eingabe muss also nicht sortiert sein.
/// - Negative Werte zählen wie 0 (aus).
List<T> retentionDrops<T>(
  List<T> items, {
  required DateTime Function(T) timeOf,
  required int days,
  required int entries,
  required DateTime now,
}) {
  final drop = List<bool>.filled(items.length, false);

  if (days > 0) {
    final limit = now.subtract(Duration(days: days));
    for (var i = 0; i < items.length; i++) {
      if (timeOf(items[i]).isBefore(limit)) drop[i] = true;
    }
  }

  if (entries > 0 && items.length > entries) {
    final order = [for (var i = 0; i < items.length; i++) i]
      ..sort((a, b) {
        final byTime = timeOf(items[b]).compareTo(timeOf(items[a]));
        return byTime != 0 ? byTime : a.compareTo(b); // neueste zuerst, stabil
      });
    for (final i in order.skip(entries)) {
      drop[i] = true;
    }
  }

  return [
    for (var i = 0; i < items.length; i++)
      if (drop[i]) items[i],
  ];
}
