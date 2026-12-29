/// Farbringe und Codes auf Widerständen (ARC-027).
///
/// Farben nach IEC 60062:2016, siehe
/// https://en.wikipedia.org/wiki/Electronic_color_code.
library;

import 'dart:math';

/// Farbe der Ringe (ARGB). Der Platz in der Liste ist die Ziffer.
const resistorDigits = [
  'black',
  'brown',
  'red',
  'orange',
  'yellow',
  'green',
  'blue',
  'violet',
  'grey',
  'white',
];

const resistorColors = {
  'pink': 0xFFFFB6C1,
  'silver': 0xFFD3D3D3,
  'gold': 0xFFDAA520,
  'black': 0xFF000000,
  'brown': 0xFFA0522D,
  'red': 0xFFFF0000,
  'orange': 0xFFFF8C00,
  'yellow': 0xFFFFFF00,
  'green': 0xFF32CD32,
  'blue': 0xFF4169E1,
  'violet': 0xFF9400D3,
  'grey': 0xFF808080,
  'white': 0xFFFFFFFF,
};

/// Zehnerpotenz des Multiplikators.
const resistorMultipliers = {
  'pink': -3,
  'silver': -2,
  'gold': -1,
  'black': 0,
  'brown': 1,
  'red': 2,
  'orange': 3,
  'yellow': 4,
  'green': 5,
  'blue': 6,
  'violet': 7,
  'grey': 8,
  'white': 9,
};

/// Toleranz in Prozent. Grau stand vor 2016 für 0,05 %.
const resistorTolerances = {
  'silver': 10,
  'gold': 5,
  'brown': 1,
  'red': 2,
  'orange': 0.05,
  'yellow': 0.02,
  'green': 0.5,
  'blue': 0.25,
  'violet': 0.1,
  'grey': 0.01,
  'grey_old': 0.05,
};

/// Toleranz ohne vierten Ring, in Prozent.
const resistorDefaultTolerance = 20;

/// Temperaturkoeffizient in 10⁻⁶ je Kelvin.
const resistorTemperatureCoefficients = {
  'black': 250,
  'brown': 100,
  'red': 50,
  'orange': 15,
  'yellow': 25,
  'green': 20,
  'blue': 10,
  'violet': 5,
  'grey': 1,
};

/// [digits] · 10^[exponent], ohne Rundungsfehler bei negativen Exponenten.
double scaled(num digits, int exponent) => exponent < 0
    ? digits / pow(10, -exponent)
    : (digits * pow(10, exponent)).toDouble();

/// Dreistelliger Wert zum EIA-96-Code 1 bis 96.
int eia96Value(int code) => (100 * pow(10, (code - 1) / 96) + 0.5).floor();
