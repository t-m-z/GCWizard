/// Maya-Kalender: Tageszählung, Lange Zählung, Haab und Tzolkin (ARC-027).
library;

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

/// `12.19.8.9.7`: Baktun, Katun, Tun, Uinal, Kin. Größere Einheiten stehen nur
/// davor, wenn es sie braucht.
String mayaLongCount(int days) {
  final parts = <int>[days % 20, days ~/ 20 % 18];
  var rest = days ~/ 360;
  while (rest > 0 || parts.length < 5) {
    parts.add(rest % 20);
    rest ~/= 20;
  }
  return parts.reversed.join('.');
}

/// `8 Cumhu`. Der erste Tag jedes Monats ist Tag 0.
String mayaHaab(int days) {
  final day = (days + 348) % 365;
  return '${day % 20} ${_haab[day ~/ 20]}';
}

/// `4 Ahau`
String mayaTzolkin(int days) =>
    '${(days + 3) % 13 + 1} ${_tzolkin[(days + 19) % 20]}';
