/// Geohashing nach dem Webcomic xkcd 426: ein Punkt je Gradfeld und Tag.
library;

import '../../../../domain/hashes/hashes.dart';
import '../../../../src/coordinate.dart';

/// Ab diesem Tag gilt die 30W-Regel.
final _ruleStart = DateTime.utc(2008, 5, 27);

/// Östlich von 30° West ist die Börse an dem Tag noch nicht offen. Dort zählt
/// der Kurs vom Tag davor.
bool usesPreviousDay(DateTime date, double longitude) =>
    longitude > -30 && !date.isBefore(_ruleStart);

/// Der Tag, dessen Eröffnungskurs zählt. Am Wochenende bleibt es Freitag;
/// Feiertage der Börse sind nicht bekannt.
DateTime dowJonesDate(DateTime date, double longitude) {
  var day = DateTime.utc(
    date.year,
    date.month,
    date.day - (usesPreviousDay(date, longitude) ? 1 : 0),
  );
  while (day.weekday > DateTime.friday) {
    day = DateTime.utc(day.year, day.month, day.day - 1);
  }
  return day;
}

String isoDate(DateTime date) => date.toIso8601String().substring(0, 10);

/// Der Punkt im Gradfeld von [field]. Das Vorzeichen zählt auch bei 0°: Das
/// Feld westlich von Greenwich ist ein anderes als das östliche.
Coordinate geohash(DateTime date, double dowJones, Coordinate field) {
  final hash = hashText(
    'md5',
    '${isoDate(date)}-${dowJones.toStringAsFixed(2)}',
  );
  double shifted(double value, String digits) {
    final degrees = value.abs().floor() + _fraction(digits);
    return value.isNegative ? -degrees : degrees;
  }

  return Coordinate(
    shifted(field.latitude, hash.substring(0, 16)),
    shifted(field.longitude, hash.substring(16)),
  );
}

/// Hexadezimalziffern als Nachkommastellen.
double _fraction(String digits) => digits
    .split('')
    .reversed
    .fold(0.0, (sum, digit) => (sum + int.parse(digit, radix: 16)) / 16);
