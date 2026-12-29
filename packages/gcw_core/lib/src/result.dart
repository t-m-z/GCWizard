/// Fehler- und Ergebnistypen des Kerns (ERR-001–003).
///
/// Sprachliche Hinweise für den Einstieg:
/// - `library;` ist eine **Library-Direktive**. Sie steht (seit Dart 3) am Anfang
///   einer Datei und dokumentiert die Datei als eigenständige Bibliothek. Der
///   Doc-Kommentar `///` darüber erscheint in der IDE als Beschreibung.
/// - `enum` erzeugt eine feste Liste benannter Werte. Ein `switch` über ein Enum
///   kennt damit alle Fälle, und der Compiler warnt, wenn einer fehlt.
/// - `final class` heißt: Diese Klasse darf **nicht erweitert** werden. Das passt
///   zu Werttypen wie Fehlern, die niemand ableiten soll.
/// - `sealed class` heißt: Alle Untertypen müssen in **derselben Bibliothek**
///   stehen. Dadurch kann der Compiler prüfen, ob ein `switch` alle Fälle
///   abdeckt („exhaustive“). Genau das nutzen `Result` und `RunEvent`.
/// - `implements Exception` macht die Klasse mit `throw`/`on` nutzbar.
library;

/// Art des Fehlers. Die UI entscheidet daraus, wie sie ihn zeigt.
enum ErrorKind {
  /// Eingabe des Nutzers ist ungültig (z. B. Division durch 0).
  input,

  /// Das Gerät/die Plattform kann etwas nicht (z. B. keine Kamera).
  capability,

  /// Datei, Netzwerk oder Speicher haben versagt.
  io,

  /// Ein Limit wurde erreicht (Zeit oder Größe).
  limit,

  /// Fehler im Programm, kein Nutzerfehler.
  internal,
}

/// Welche Art Limit erreicht wurde.
enum LimitKind { time, size }

/// Typisierter Fehler. Die Logik **wirft nicht** bei erwarteten Fehlern,
/// sondern gibt `Err(AppException(...))` zurück (ERR-002).
final class AppException implements Exception {
  /// Stabiler Schlüssel für die Übersetzung, z. B. `error_divide_by_zero`.
  final String code;

  /// Grobe Kategorie; steuert HTTP-Status und UI-Darstellung.
  final ErrorKind kind;

  /// Nur bei `ErrorKind.limit` gesetzt: Zeit oder Größe?
  final LimitKind? limitKind;

  /// Zusatzdaten für die Anzeige (z. B. Feldname). Bewusst klein halten.
  final Map<String, Object?> fields;

  /// Normaler Konstruktor. `const` erlaubt konstante Instanzen; dadurch kann
  /// ein Fehler ohne Laufzeitkosten als Konstante im Code stehen.
  const AppException(
    this.code, {
    this.kind = ErrorKind.input,
    this.limitKind,
    this.fields = const {},
  });

  /// **Factory-Konstruktor**: Er heißt wie die Klasse, gibt aber ein fertiges
  /// Objekt zurück, statt Felder selbst zu setzen. Hier ist er praktisch, weil
  /// `code` und `kind` fest zum Limit gehören – man kann sie nicht vergessen.
  /// (Ein `factory` darf **nicht** `const` sein; die Instanz entsteht zur Laufzeit.)
  factory AppException.limit({required LimitKind kind}) =>
      AppException('error_limit', kind: ErrorKind.limit, limitKind: kind);

  @override
  String toString() => 'AppException($code, $kind)';
}

/// `Ok` **oder** `Err` – nie ein stiller Defaultwert (Q1).
///
/// `sealed` + zwei `final class`-Varianten: Ein `switch` über `Result` muss
/// beide Fälle behandeln, sonst kompiliert der Code nicht.
sealed class Result<T> {
  const Result();

  /// Rechnet mit dem Wert weiter; ein Fehler bleibt derselbe Fehler.
  Result<R> map<R>(R Function(T value) convert) =>
      flatMap((value) => Ok(convert(value)));

  /// Wie [map], wenn auch der nächste Schritt fehlschlagen kann.
  Result<R> flatMap<R>(Result<R> Function(T value) next) => switch (this) {
    Ok(:final value) => next(value),
    Err(:final error) => Err(error),
  };
}

/// Erfolg mit Wert.
final class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}

/// Fehlschlag mit typisiertem Fehler.
final class Err<T> extends Result<T> {
  final AppException error;
  const Err(this.error);
}
