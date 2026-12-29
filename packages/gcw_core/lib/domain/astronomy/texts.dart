/// Gemeinsame Eingaben und Texte der Astronomie-Tools.
library;

import '../../src/coords.dart';
import '../../src/fields.dart';
import '../../src/result.dart';
import '../coordinates/input.dart';
import 'astronomy.dart';

/// Ort und Zeitpunkt aus der Eingabe. Die Reihen für die Erdbahn gelten etwa
/// 4000 Jahre vor und nach 2000.
Result<({Coordinate place, AstroTime time})> readPlaceAndTime(
  CoordinateValue location,
  DateTime date,
  String zone,
) {
  if (date.year < -2000 || date.year > 6000) {
    return const Err(AppException('error_astronomy_year'));
  }
  return readCoordinates([location]).map(
    (places) => (
      place: places.single,
      time: AstroTime.of(date.subtract(timeZoneOffset(zone))),
    ),
  );
}

/// Zeitpunkt in der Zeitzone, auf Sekunden gerundet; ohne Zeitpunkt ein Strich.
String timeText(AstroTime? time, String zone) => time == null
    ? '–'
    : formatDateTime(
        time.dateTime
            .add(const Duration(milliseconds: 500))
            .add(timeZoneOffset(zone)),
        separator: ' ',
      );

String degreesText(double degrees) => '${degrees.toStringAsFixed(2)}°';

/// Stunden als `HH:MM:SS`.
String hoursText(double hours) {
  final seconds = (hours * 3600).round() % 86400;
  return [
    seconds ~/ 3600,
    seconds ~/ 60 % 60,
    seconds % 60,
  ].map((part) => '$part'.padLeft(2, '0')).join(':');
}
