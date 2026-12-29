/// Maya-Kalender: Tageszählung, Lange Zählung, Haab und Tzolkin (ARC-027).
library;

import 'dart:math';

/// Zuordnung zum Julianischen Tag: der Tag der Langen Zählung 0.0.0.0.0.
enum MayaCorrelation {
  thompson(584283),
  smiley(482699),
  weitzel(774078);

  const MayaCorrelation(this.start);

  final int start;
}

const _tzolkin = [
  'Imix', 'Ik', 'Akbal', 'Kan', 'Chiccan', 'Cimi', 'Manik', //
  'Lamat', 'Muluc', 'Oc', 'Chuen', 'Eb', 'Ben', 'Ix', 'Men',
  'Cib', 'Caban', 'Etznab', 'Cauac', 'Ahau',
];

const _haab = [
  'Pop', 'Uo', 'Zip', 'Zotz', 'Tzek', 'Xul', 'Yaxkin', //
  'Mol', 'Chen', 'Yax', 'Zac', 'Ceh', 'Mac', 'Kankin', 'Muan',
  'Pax', 'Kayab', 'Cumhu', 'Uayeb',
];

/// Die Stellen der Langen Zählung, die höchste zuerst. Vorn stehen Nullen, bis
/// es mindestens [places] sind.
List<int> mayaLongCountDigits(int days, {int places = 1}) {
  final digits = <int>[days % 20, days ~/ 20 % 18];
  for (var rest = days ~/ 360; rest > 0; rest ~/= 20) {
    digits.add(rest % 20);
  }
  while (digits.length > places && digits.last == 0) {
    digits.removeLast();
  }
  while (digits.length < places) {
    digits.add(0);
  }
  return digits.reversed.toList();
}

/// Mehr Tage zählt [mayaDaysOf] nicht, damit nichts überläuft.
const _tooManyDays = 1000000000;

/// Die Tage zu Stellen der Langen Zählung, die höchste zuerst; `null`, wenn die
/// vorletzte über 17 liegt.
int? mayaDaysOf(List<int> digits) {
  var days = 0;
  for (final (i, digit) in digits.indexed) {
    final uinal = i == digits.length - 2;
    if (uinal && digit > 17) return null;
    days = min(days * (uinal ? 18 : 20) + digit, _tooManyDays);
  }
  return days;
}

/// `12.19.8.9.7`: Baktun, Katun, Tun, Uinal, Kin. Größere Einheiten stehen nur
/// davor, wenn es sie braucht.
String mayaLongCount(int days) =>
    mayaLongCountDigits(days, places: 5).join('.');

/// `8 Cumhu`. Der erste Tag jedes Monats ist Tag 0.
String mayaHaab(int days) {
  final day = (days + 348) % 365;
  return '${day % 20} ${_haab[day ~/ 20]}';
}

/// `4 Ahau`
String mayaTzolkin(int days) =>
    '${(days + 3) % 13 + 1} ${_tzolkin[(days + 19) % 20]}';
