/// Was ein laufendes Skript sich merkt und was Funktionen ändern dürfen.
library;

import '../../src/coordinate.dart';
import '../../src/run_contract.dart';
import '../randomizer/seeded_random.dart';
import 'drawing.dart';
import 'values.dart';

/// Eine Funktion mit fester Zahl von Werten in Klammern. Funktionen ohne
/// Ergebnis liefern `''`.
typedef ScriptFunction = ({
  int arguments,
  Object Function(ScriptState state, List<Object> args) call,
});

final class Variable {
  Object? value;
}

final class ScriptState {
  ScriptState(
    this.ctx, {
    required Coordinate start,
    required int seed,
    required this.now,
  }) : latitude = start.latitude,
       longitude = start.longitude,
       random = SeededRandom(seed);

  final RunContext ctx;

  /// Zeitpunkt für `DATE()` und `TIME()`.
  final DateTime now;
  final SeededRandom random;

  /// Letzter Wert von `RND`.
  double lastRandom = 0;

  final _variables = <String, Variable>{};

  /// Die Variable mit diesem Namen; ohne Wert, solange sie niemand benutzt.
  Variable variable(String name) => _variables[name] ??= Variable();

  /// Alle benutzten Variablen mit ihrem Wert.
  Map<String, Object> get values => {
    for (final MapEntry(:key, :value) in _variables.entries)
      if (value.value case final value?) key: value,
  };

  /// Die Koordinate, mit der `GETLAT()` und viele andere Funktionen arbeiten.
  double latitude;
  double longitude;
  Coordinate get coordinate => Coordinate(latitude, longitude);
  void moveTo(Coordinate target) {
    latitude = target.latitude;
    longitude = target.longitude;
  }

  final waypoints = <Coordinate>[];

  /// Die offene Datei. Beim Schreiben entstehen auch Werte über 255.
  List<int> file = [];
  int filePosition = 0;

  /// Geschriebene Dateien enden mit einer 0, die nicht mehr zum Inhalt zählt.
  bool fileWritten = false;
  int get fileEnd => fileWritten ? file.length - 1 : file.length;

  final drawing = ScriptDrawing();

  /// Rechnung, auf die das Skript nach dieser Anweisung wartet.
  Future<void> Function()? pending;
}

/// Prüft Breite und Länge.
Coordinate coordinateOf(Object latitude, Object longitude) {
  final lat = toReal(latitude), lon = toReal(longitude);
  if (!(lat.abs() <= 90)) throw ScriptError.latitude;
  if (!(lon.abs() <= 180)) throw ScriptError.longitude;
  return Coordinate(lat, lon);
}
