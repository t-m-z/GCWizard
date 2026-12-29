/// Aufgang, Höchststand und Untergang an einem Tag.
library;

import '../../src/coordinate.dart';
import 'astronomy.dart';

enum SkyEvent { rise, culmination, set }

/// Die Zeiten rund um den Höchststand der Sonne am Tag ab [dayStart]. Eine fehlt,
/// wenn die Sonne die Höhe an diesem Tag nicht erreicht.
///
/// Am Abend zählen auch Zeiten nach Mitternacht, am Morgen auch solche davor:
/// Die Dämmerung im Sommer endet oft erst am nächsten Tag.
({
  AstroTime noon,
  Map<double?, AstroTime?> mornings,
  Map<double?, AstroTime?> evenings,
})
sunTimes(Coordinate place, AstroTime dayStart, List<double?> altitudes) {
  final noon = nextCulmination(SkyBody.sun, place, dayStart);
  AstroTime? find(double? altitude, {required bool rising}) {
    final found = crossings(
      SkyBody.sun,
      place,
      rising ? noon.plus(-0.5) : noon,
      rising ? noon : noon.plus(0.5),
      rising: rising,
      altitude: altitude,
    );
    return rising ? found.lastOrNull : found.firstOrNull;
  }

  return (
    noon: noon,
    mornings: {
      for (final altitude in altitudes) altitude: find(altitude, rising: true),
    },
    evenings: {
      for (final altitude in altitudes) altitude: find(altitude, rising: false),
    },
  );
}

/// Was der Mond am Tag ab [dayStart] tut, nach der Zeit geordnet. Fehlt zum
/// ersten Ereignis der Aufgang oder zum letzten der Untergang, kommen die
/// Ereignisse vom Tag davor oder danach hinzu.
List<(SkyEvent, AstroTime)> moonEvents(Coordinate place, AstroTime dayStart) {
  final start = dayStart.plus(-2), end = dayStart.plus(3);
  final events = [
    for (final rising in [true, false])
      for (final time in crossings(
        SkyBody.moon,
        place,
        start,
        end,
        rising: rising,
      ))
        (rising ? SkyEvent.rise : SkyEvent.set, time),
  ];
  var culmination = nextCulmination(SkyBody.moon, place, start);
  while (culmination.ut < end.ut) {
    events.add((SkyEvent.culmination, culmination));
    culmination = nextCulmination(SkyBody.moon, place, culmination.plus(0.1));
  }
  events.sort((a, b) => a.$2.ut.compareTo(b.$2.ut));

  final dayEnd = dayStart.plus(1);
  var first = events.indexWhere((event) => event.$2.ut >= dayStart.ut);
  var last = events.lastIndexWhere((event) => event.$2.ut < dayEnd.ut);
  // Nahe den Polen vergeht auch ein Tag ohne Ereignis: dann das nächste.
  if (last < first) last = first;
  final rise = events.lastIndexWhere((e) => e.$1 == SkyEvent.rise, first);
  if (rise >= 0) first = rise;
  final set = events.indexWhere((e) => e.$1 == SkyEvent.set, last);
  if (set >= 0) last = set;
  return events.sublist(first, last + 1);
}
