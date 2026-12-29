/// Wochentage, Kalenderwochen und Ostern im gregorianischen Kalender
/// (ARC-027). Alle Daten sind UTC und stehen auf 0 Uhr.
library;

import '../../src/fields.dart';

/// Textschlüssel des Wochentags.
String weekdayKey(DateTime date) => 'dates.weekday_${date.weekday}';

/// `2023-06-17`
String formatDate(DateTime date) => formatDateTime(date).split('T').first;

int daysBetween(DateTime start, DateTime end) => end.difference(start).inDays;

/// 1 für den 1. Januar.
int dayOfYear(DateTime date) => daysBetween(DateTime.utc(date.year), date) + 1;

/// Woche der Zählung ab dem 1. Januar: Er liegt immer in Woche 1, jeder Sonntag
/// beginnt eine neue, und am Jahresende bricht die Zählung ab.
int weekFromJanuaryFirst(DateTime date) =>
    (dayOfYear(date) + DateTime.utc(date.year).weekday % 7 - 1) ~/ 7 + 1;

/// Zwei Arten, volle Kalenderwochen zu zählen.
enum WeekSystem {
  /// ISO 8601: ab Montag, Woche 1 enthält den 4. Januar.
  iso,

  /// USA: ab Sonntag, Woche 1 enthält den 1. Januar.
  us;

  /// Erster Tag der Woche 1 von [year].
  DateTime _firstWeek(int year) {
    final date = DateTime.utc(year, 1, this == iso ? 4 : 1);
    final back = this == iso ? date.weekday - 1 : date.weekday % 7;
    return date.subtract(Duration(days: back));
  }

  /// Woche von [date] und das Jahr, zu dem sie gehört.
  ({int year, int week}) weekOf(DateTime date) {
    var year = date.year + 1;
    while (date.isBefore(_firstWeek(year))) {
      year--;
    }
    return (year: year, week: daysBetween(_firstWeek(year), date) ~/ 7 + 1);
  }

  /// Erster Tag der Woche; `null`, wenn das Jahr sie nicht hat.
  DateTime? startOf(int year, int week) {
    final start = _firstWeek(year).add(Duration(days: 7 * (week - 1)));
    return week >= 1 && start.isBefore(_firstWeek(year + 1)) ? start : null;
  }
}

/// Ostersonntag nach Jean Meeus, Astronomical Algorithms.
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - b ~/ 4 - g + 15) % 30;
  final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final n = h + l - 7 * m + 114;
  return DateTime.utc(year, n ~/ 31, n % 31 + 1);
}
