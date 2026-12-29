/// Umrechnung zwischen Kalendern über den Julianischen Tag (ARC-027).
///
/// Ein Tag ist hier eine ganze Zahl, die Nummer des Julianischen Tages, der
/// mittags beginnt. Der 1. Januar 2000 ist 2451545.
library;

/// Ein Datum in einem beliebigen Kalender. Monate und Tage zählen ab 1.
typedef CalendarDate = ({int year, int month, int day});

/// Kalender mit Jahr, Monat und Tag.
enum CalendarSystem {
  gregorian(_gregorianDay, null),
  julian(_julianDay, null),
  islamic(_islamicDay, 1948440),
  hebrew(_hebrewDay, 347998),
  persian(_persianDay, 1952063),
  coptic(_copticDay, 1825030);

  const CalendarSystem(this._dayOf, this.firstDay);

  final int Function(int year, int month, int day) _dayOf;

  /// Tag 1.1.1. `null`: Der Kalender zählt auch Jahre davor.
  final int? firstDay;

  /// Der Julianische Tag; `null`, wenn es das Datum nicht gibt.
  int? dayOf(CalendarDate date) {
    final (:year, :month, :day) = date;
    if (firstDay != null && year < 1) return null;
    if (month < 1 || month > monthsIn(year)) return null;
    if (day < 1 || day > _monthLength(year, month)) return null;
    return _dayOf(year, month, day);
  }

  /// Das Datum des Tages; `null` vor dem Beginn des Kalenders.
  CalendarDate? dateOf(int day) {
    final first = firstDay;
    if (first != null && day < first) return null;
    // Geschätztes Jahr, höchstens wenige Jahre zu früh.
    var year = switch (this) {
      gregorian || julian => (day / 366).floor() - 4800,
      islamic => (day - first!) ~/ 355 + 1,
      _ => (day - first!) ~/ 366 + 1,
    };
    // Ein Schritt je 366 Tage Abstand; der Fehler schrumpft dabei jedes Mal.
    while (_dayOf(year + 1, 1, 1) <= day) {
      final step = (day - _dayOf(year + 1, 1, 1)) ~/ 385;
      year += step + 1;
    }
    var month = 1;
    var rest = day - _dayOf(year, 1, 1) + 1;
    while (rest > _monthLength(year, month)) {
      rest -= _monthLength(year, month);
      month++;
    }
    return (year: year, month: month, day: rest);
  }

  int monthsIn(int year) => switch (this) {
    hebrew => _hebrewLeap(year) ? 13 : 12,
    coptic => 13,
    _ => 12,
  };

  int _monthLength(int year, int month) {
    final next = month == monthsIn(year)
        ? _dayOf(year + 1, 1, 1)
        : _dayOf(year, month + 1, 1);
    return next - _dayOf(year, month, 1);
  }

  /// Namen der Monate; leer für Kalender mit den heute üblichen Monaten.
  List<String> monthNames(int year) => switch (this) {
    gregorian || julian => const [],
    islamic => _islamicMonths,
    persian => _persianMonths,
    coptic => _copticMonths,
    hebrew => [
      ..._hebrewMonths.take(5),
      if (_hebrewLeap(year)) ...['Adar aleph', 'Adar beth'] else 'Adar',
      ..._hebrewMonths.skip(5),
    ],
  };

  /// `2023-06-17` oder `16 Shawwal 1442`.
  String format(CalendarDate date) {
    final names = monthNames(date.year);
    if (names.isNotEmpty) {
      return '${date.day} ${names[date.month - 1]} ${date.year}';
    }
    String pad(int n, int width) => '$n'.padLeft(width, '0');
    return '${date.year < 0 ? '-' : ''}${pad(date.year.abs(), 4)}'
        '-${pad(date.month, 2)}-${pad(date.day, 2)}';
  }
}

/// Liest `2023-06-17`, `17.6.2023` oder `17 Shawwal 1442`; [names] sind die
/// Monatsnamen eines Jahres.
CalendarDate? parseCalendarDate(
  String text,
  List<String> Function(int year) names,
) {
  final trimmed = text.trim();
  final iso = RegExp(r'^(-?\d{1,6})-(\d{1,2})-(\d{1,2})$').firstMatch(trimmed);
  if (iso != null) {
    return (
      year: int.parse(iso[1]!),
      month: int.parse(iso[2]!),
      day: int.parse(iso[3]!),
    );
  }
  final parts = RegExp(r'^(\d{1,2})(?:\.\s*|\s+)(.*?)(?:\.\s*|\s+)(-?\d{1,6})$')
      .firstMatch(trimmed);
  if (parts == null) return null;
  final year = int.parse(parts[3]!);
  final month =
      int.tryParse(parts[2]!) ??
      names(year).map(_plain).toList().indexOf(_plain(parts[2]!)) + 1;
  return month < 1
      ? null
      : (year: year, month: month, day: int.parse(parts[1]!));
}

/// Kleinbuchstaben ohne Längenstriche, Akzente und Satzzeichen.
String _plain(String name) => name
    .toLowerCase()
    .replaceAll('ā', 'a')
    .replaceAll('é', 'e')
    .replaceAll(RegExp('[^a-z]'), '');

// Zahl des Tages --------------------------------------------------------------

/// Nummer des Tages im Julianischen Kalender, ohne Rücksicht auf Schaltregeln
/// der Jahrhunderte. Das Jahr beginnt dafür im März.
int _julianDay(int year, int month, int day) {
  final (y, m) = _fromMarch(year, month);
  return day + (153 * m + 2) ~/ 5 + 365 * y + (y / 4).floor() - 32083;
}

int _gregorianDay(int year, int month, int day) {
  final (y, _) = _fromMarch(year, month);
  return _julianDay(year, month, day) +
      38 -
      (y / 100).floor() +
      (y / 400).floor();
}

(int, int) _fromMarch(int year, int month) =>
    month > 2 ? (year + 4800, month - 3) : (year + 4799, month + 9);

/// Der gerechnete islamische Kalender mit 11 Schaltjahren in 30 Jahren.
int _islamicDay(int year, int month, int day) =>
    1948439 +
    354 * (year - 1) +
    (11 * year + 3) ~/ 30 +
    (59 * (month - 1) + 1) ~/ 2 +
    day;

/// Zwölf Monate zu 30 Tagen. Die fünf Zusatztage hängen bis zum Jahr 375 am
/// achten Monat, danach am zwölften; dort zählen sie als Tag 31 bis 35.
int _persianDay(int year, int month, int day) =>
    1952062 +
    365 * (year - 1) +
    30 * (month - 1) +
    (month > 8 && year < 376 ? 5 : 0) +
    day;

/// Zwölf Monate zu 30 Tagen und ein dreizehnter mit fünf oder sechs.
int _copticDay(int year, int month, int day) =>
    1825029 + 365 * (year - 1) + year ~/ 4 + 30 * (month - 1) + day;

bool _hebrewLeap(int year) => (7 * year + 1) % 19 < 7;

int _hebrewDay(int year, int month, int day) {
  final newYear = _hebrewNewYear(year);
  final length = _hebrewNewYear(year + 1) - newYear;
  final lengths = [
    30,
    length % 10 == 5 ? 30 : 29,
    length % 10 == 3 ? 29 : 30,
    29,
    30,
    if (_hebrewLeap(year)) 30,
    29,
    30,
    29,
    30,
    29,
    30,
    29,
  ];
  return lengths.take(month - 1).fold(newYear, (sum, days) => sum + days) +
      day -
      1;
}

/// 1. Tischri: der Tag des Neumonds mit den vier Verschiebungen.
int _hebrewNewYear(int year) {
  final before = _hebrewMolad(year - 1);
  final own = _hebrewMolad(year);
  final after = _hebrewMolad(year + 1);
  final shift = after - own == 356
      ? 2
      : own - before == 382
      ? 1
      : 0;
  return 347998 + own + shift;
}

/// Tage vom ersten Neujahr bis zum Neumond des Jahres. Ein Tag hat 25920
/// Teile, ein Monat 29 Tage und 13753 Teile.
int _hebrewMolad(int year) {
  final months = ((235 * year - 234) / 19).floor();
  final day = 29 * months + ((12084 + 13753 * months) / 25920).floor();
  return (3 * (day + 1)) % 7 < 3 ? day + 1 : day;
}

// Potrzebie -------------------------------------------------------------------

/// 1. Oktober 1952, der erste Tag des Kalenders von Donald E. Knuth.
const _potrzebieStart = 2434287;

const _potrzebieMonths = [
  'Tales', 'Calculated', 'To', 'Drive', 'You', //
  'Humor', 'In', 'A', 'Jugular', 'Vein',
];

/// `7 Calculated 201 C.M.`: Jahre zu 100, Monate zu 10 Tagen. Davor zählen die
/// Tage rückwärts mit `B.M.` (Before MAD).
String formatPotrzebie(int day) {
  final days = (day - _potrzebieStart).abs();
  return '${days % 10 + 1} ${_potrzebieMonths[days ~/ 10 % 10]} '
      '${days ~/ 100} ${day < _potrzebieStart ? 'B.M.' : 'C.M.'}';
}

int? parsePotrzebie(String text) {
  final suffix = RegExp(
    r'\s*([bc])\.?\s*m\.?$',
    caseSensitive: false,
  ).firstMatch(text.trim());
  final date = parseCalendarDate(
    suffix == null ? text : text.trim().substring(0, suffix.start),
    (_) => _potrzebieMonths,
  );
  if (date == null || date.year < 0) return null;
  if (date.month > 10 || date.month < 1 || date.day > 10 || date.day < 1) {
    return null;
  }
  final days = date.year * 100 + (date.month - 1) * 10 + date.day - 1;
  return suffix?[1]!.toLowerCase() == 'b'
      ? _potrzebieStart - days
      : _potrzebieStart + days;
}

// Namen -----------------------------------------------------------------------

/// 0 = Montag.
int weekdayOf(int day) => day % 7;

String islamicWeekday(int day) => const [
  'yaum al-ithnayna',
  'yaum ath-thalatha',
  'yaum al-arba`a',
  'yaum al-chamis',
  'yaum al-dschum`a',
  'yaum as-sabt',
  'yaum al-ahad',
][weekdayOf(day)];

String persianWeekday(int day) => const [
  'do – Schambé',
  'ße – Schambé',
  'tschahár – Schambé',
  'pansch – Schambé',
  'Djomé',
  'Schambé',
  'yek – Schambé',
][weekdayOf(day)];

String hebrewWeekday(int day) => const [
  'Jom Scheni',
  'Jom Schlischi',
  'Jom Revi’i',
  'Jom Chamischi',
  'Jom Schischi',
  'Schabbat',
  'Jom Rischon',
][weekdayOf(day)];

const _islamicMonths = [
  'Muharram',
  'Safar',
  'Rabi al-Awwal',
  'Rabi al-Akhir',
  'Djumada l-Ula',
  'Djumada t-Akhira',
  'Radjab',
  'Shaban',
  'Ramadan',
  'Shawwal',
  'Dhu l-Kada',
  'Dhu l-Hidjdja',
];

const _persianMonths = [
  'Farwardin',
  'Ordibehescht',
  'Chordād',
  'Tir',
  'Mordād',
  'Schahriwar',
  'Mehr',
  'Ābān',
  'Āzar',
  'Déi',
  'Bahman',
  'Esfand',
];

const _copticMonths = [
  'Thoth',
  'Paophi',
  'Athyr',
  'Cohiac',
  'Tybi',
  'Mechir',
  'Phamenoth',
  'Pharmouthi',
  'Pachons',
  'Payni',
  'Epiphi',
  'Mesori',
  'Epagomenai',
];

/// Ohne den Adar, der in Schaltjahren zweimal vorkommt.
const _hebrewMonths = [
  'Tishri',
  'Heshvan',
  'Kislev',
  'Tevet',
  'Shevat',
  'Nisan',
  'Iyar',
  'Sivan',
  'Tammuz',
  'Av',
  'Elul',
];
