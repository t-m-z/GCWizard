/// Gefühlte Temperaturen und Windstärken (ARC-027).
library;

import 'dart:math';

import '../../src/output.dart';
import '../../src/result.dart';
import '../../src/run_contract.dart';
import '../measures/measures.dart';

/// Temperatur in °C und relative Luftfeuchtigkeit in Prozent.
typedef Air = ({double celsius, double humidity});

Result<double> airTemperature(RunContext ctx, double value, String unit) {
  final celsius = toBaseUnit(value, unitOf(ctx, 'temperature', unit));
  return celsius.isFinite && celsius >= -100 && celsius <= 100
      ? Ok(celsius)
      : const Err(
          AppException(
            'error_weather_temperature',
            fields: {'field': 'temperature'},
          ),
        );
}

Result<Air> air(
  RunContext ctx,
  double temperature,
  String unit,
  double humidity,
) => airTemperature(ctx, temperature, unit).flatMap(
  (celsius) => humidity >= 0 && humidity <= 100
      ? Ok((celsius: celsius, humidity: humidity))
      : const Err(
          AppException('error_weather_humidity', fields: {'field': 'humidity'}),
        ),
);

/// Hitzeindex in °C, https://de.wikipedia.org/wiki/Hitzeindex
double heatIndex(Air air) {
  final (celsius: t, humidity: h) = air;
  return -8.784695 +
      1.61139411 * t +
      2.338549 * h -
      0.14611605 * t * h -
      1.2308094e-2 * t * t -
      1.6424828e-2 * h * h +
      2.211732e-3 * t * t * h +
      7.2546e-4 * t * h * h -
      3.582e-6 * t * t * h * h;
}

/// Humidex, https://en.wikipedia.org/wiki/Humidex
double humidex(Air air) {
  final (celsius: t, humidity: h) = air;
  final pressure = 6.112 * pow(10, 7.5 * t / (237.7 + t)) * h / 100;
  return t + 5 / 9 * (pressure - 10);
}

/// Taupunkt in °C, `null` bei völlig trockener Luft,
/// https://myscope.net/taupunkttemperatur/
double? dewPoint(Air air) {
  final (celsius: t, humidity: h) = air;
  if (h == 0) return null;
  final (a, b) = t >= 0 ? (7.5, 237.3) : (7.6, 240.7);
  final v = a * t / (b + t) + log(h / 100) / ln10;
  return b * v / (a - v);
}

/// Summer Simmer Index in °C, http://summersimmer.com/home.htm
double summerSimmerIndex(Air air) {
  final f = air.celsius * 1.8 + 32;
  final index = 1.98 * (f - (0.55 - 0.0055 * air.humidity) * (f - 58)) - 56.83;
  return (index - 32) * 5 / 9;
}

/// Feuchtkugeltemperatur in °C nach Stull,
/// https://en.wikipedia.org/wiki/Wet-bulb_temperature
double wetBulbTemperature(Air air) {
  final (celsius: t, humidity: h) = air;
  return t * atan(0.151977 * sqrt(h + 8.313659)) +
      atan(t + h) -
      atan(h - 1.676331) +
      0.00391838 * pow(h, 1.5) * atan(0.023101 * h) -
      4.686035;
}

/// Windchill in °C, https://www.weather.gov/epz/wxcalc_windchill
double windchill(double celsius, double metersPerSecond) =>
    13.12 +
    0.6215 * celsius +
    (0.3965 * celsius - 11.37) * pow(metersPerSecond * 3.6, 0.16);

/// Der Hinweis zur höchsten Schwelle, die [value] überschreitet.
String weatherHint(double value, String below, List<(double, String)> above) =>
    above
        .where((entry) => value > entry.$1)
        .fold(below, (_, entry) => entry.$2);

/// Ergebnis und Hinweise untereinander.
SectionsOutput weatherOutput(
  String labelKey,
  TextOutput result,
  List<String> hints, {
  List<({String labelKey, ToolOutput output})> more = const [],
}) => SectionsOutput([
  (labelKey: labelKey, output: result),
  ...more,
  (
    labelKey: 'weather.hint',
    output: TableOutput(
      const ['weather.hint'],
      [
        for (final hint in hints) [hint],
      ],
      translatedColumns: const {0},
      sortTranslated: false,
    ),
  ),
]);

/// Windstärke nach Beaufort, 0 bis 17.
int beaufort(double metersPerSecond) => metersPerSecond > 60
    ? 17
    : min(17, pow((metersPerSecond * 10).round() / 10 / 0.836, 2 / 3).round());

/// Kleinste und größte Geschwindigkeit in m/s, auf Zehntel genau. Stärke 17
/// ist nach oben offen.
(double, double?) beaufortSpeeds(int force) {
  if (force == 17) return (56.1, null);
  final speeds = [
    for (var i = 0; i < 570; i++)
      if (beaufort(i / 10) == force) i / 10,
  ];
  return (speeds.first, speeds.last);
}
