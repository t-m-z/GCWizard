// Kalenderumrechnung: Fälle der alten Tests, bekannte Daten und Hin- und
// Rückweg für jeden Tag.
import 'package:gcw_core/domain/calendars/calendars.dart';
import 'package:gcw_core/domain/calendars/maya.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<Map<String, String>> _run(Map<String, Object?> values) async {
  final output = await runOk('dates_calendar', values) as SectionsOutput;
  return {
    for (final section in output.sections)
      for (final row in (section.output as TableOutput).rows)
        '${section.labelKey.split('.').last} ${row[0].split('.').last}': row[1],
  };
}

Future<String> _code(Map<String, Object?> values) async =>
    (await runErr('dates_calendar', values)).code;

String _date(CalendarSystem system, int day) =>
    system.format(system.dateOf(day)!);

void main() {
  test('Der Tag der alten Tests in allen Kalendern', () async {
    expect(await _run({'calendar': 'julian_date', 'date': '2459363'}), {
      'dates gregorian': '2021-05-28',
      'dates julian': '2021-05-15',
      'dates islamic': '16 Shawwal 1442',
      'dates hebrew': '17 Sivan 5781',
      'dates persian': '16 Bahman 1390',
      'dates coptic': '20 Pachons 1737',
      'dates potrzebie': '7 A 250 C.M.',
      'maya long_count': '13.0.8.10.0',
      'maya haab': '18 Zip',
      'maya tzolkin': '3 Ahau',
      'maya day_count': '1875080',
      'day_counts julian_date': '2459363',
      'day_counts modified_julian_date': '59362.5',
      'day_counts unix': '1622203200',
      'day_counts excel': '44344',
      'weekday gregorian': 'dates.weekday_5',
      'weekday islamic': 'yaum al-dschum`a',
      'weekday hebrew': 'Jom Schischi',
      'weekday persian': 'Djomé',
    });
  });

  test('Hin und zurück für jeden Tag, ohne Lücken', () {
    for (final system in CalendarSystem.values) {
      final from = system.firstDay ?? 0;
      for (final start in [from, 2088000, 2305000, 2440000]) {
        CalendarDate? previous;
        for (var day = start; day < start + 15000; day++) {
          final date = system.dateOf(day)!;
          expect(system.dayOf(date), day);
          expect(
            parseCalendarDate(system.format(date), system.monthNames),
            date,
          );
          if (previous != null && date.day != previous.day + 1) {
            expect(date.day, 1);
          }
          previous = date;
        }
      }
      expect(system.dayOf(system.dateOf(99999999)!), 99999999);
    }
  });

  test('Bekannte Tage', () {
    int gregorian(int year, int month, int day) =>
        CalendarSystem.gregorian.dayOf((year: year, month: month, day: day))!;
    expect(gregorian(2000, 1, 1), 2451545);
    expect(gregorian(1582, 10, 15), 2299161);
    expect(_date(CalendarSystem.julian, 2299160), '1582-10-04');
    expect(_date(CalendarSystem.julian, 0), '-4712-01-01');
    expect(_date(CalendarSystem.julian, 1948440), '0622-07-16');
    // Rosch ha-Schana, Pessach und der letzte Tag eines Schaltjahres.
    final hebrew = CalendarSystem.hebrew;
    expect(_date(hebrew, gregorian(2023, 9, 16)), '1 Tishri 5784');
    expect(_date(hebrew, gregorian(2024, 3, 24)), '14 Adar beth 5784');
    expect(_date(hebrew, gregorian(2024, 2, 10)), '1 Adar aleph 5784');
    expect(_date(hebrew, gregorian(2024, 4, 23)), '15 Nisan 5784');
    expect(_date(hebrew, gregorian(2024, 10, 2)), '29 Elul 5784');
    expect(_date(hebrew, gregorian(2023, 3, 7)), '14 Adar 5783');
    expect(_date(hebrew, gregorian(2021, 4, 12)), '30 Nisan 5781');
    final coptic = CalendarSystem.coptic;
    expect(_date(coptic, gregorian(2023, 9, 11)), '6 Epagomenai 1739');
    expect(_date(coptic, gregorian(2023, 9, 12)), '1 Thoth 1740');
    expect(_date(coptic, 1825030), '1 Thoth 1');
    // Die fünf Zusatztage wandern vom achten an den zwölften Monat.
    final persian = CalendarSystem.persian;
    expect(persian.dayOf((year: 375, month: 8, day: 35)), isNotNull);
    expect(persian.dayOf((year: 376, month: 8, day: 31)), isNull);
    expect(persian.dayOf((year: 376, month: 12, day: 35)), isNotNull);
  });

  test('Potrzebie', () {
    expect(formatPotrzebie(2434287), '1 Tales 0 C.M.');
    // Beispiel aus der englischen Wikipedia: 29. Oktober 2007.
    expect(formatPotrzebie(2454403), '7 Calculated 201 C.M.');
    for (final day in [2434000, 2434286, 2434288, 2459363]) {
      expect(parsePotrzebie(formatPotrzebie(day)), day);
    }
    expect(parsePotrzebie('1.1.0'), 2434287);
    expect(parsePotrzebie('11.1.0'), isNull);
    expect(parsePotrzebie('1.11.0'), isNull);
  });

  test('Maya', () {
    expect(mayaLongCount(0), '0.0.0.0.0');
    expect(mayaHaab(0), '8 Cumhu');
    expect(mayaTzolkin(0), '4 Ahau');
    expect(mayaLongCount(1872000), '13.0.0.0.0');
    expect(mayaHaab(1872000), '3 Kankin');
    expect(mayaTzolkin(1872000), '4 Ahau');
    expect(mayaHaab(17), '0 Pop');
    expect(mayaHaab(16), '4 Uayeb');
    expect(mayaLongCount(2880000), '1.0.0.0.0.0');
  });

  test('Zahlen als Eingabe', () async {
    Future<String> gregorian(String calendar, String date) async =>
        (await _run({'calendar': calendar, 'date': date}))['dates gregorian']!;
    expect(await gregorian('excel', '1'), '1900-01-01');
    expect(await gregorian('excel', '59'), '1900-02-28');
    expect(await gregorian('excel', '61'), '1900-03-01');
    expect(await gregorian('excel', '46385'), '2026-12-29');
    expect(await gregorian('unix', '0'), '1970-01-01');
    expect(await gregorian('unix', '86399'), '1970-01-01');
    expect(await gregorian('unix', '86400'), '1970-01-02');
    expect(await gregorian('unix', '-1'), '1969-12-31');
    expect(await gregorian('modified_julian_date', '0'), '1858-11-17');
    expect(await gregorian('julian_date', '2459362,5'), '2021-05-28');
    expect(await gregorian('julian_date', '2459362.4'), '2021-05-27');
    for (final number in ['59', '61', '46385']) {
      final result = await _run({'calendar': 'excel', 'date': number});
      expect(result['day_counts excel'], number);
    }
  });

  test('Fehler', () async {
    Future<String> code(String calendar, String date) =>
        _code({'calendar': calendar, 'date': date});
    expect(await code('gregorian', '1900-02-29'), 'error_calendar_date');
    expect(await code('gregorian', '5'), 'error_calendar_date');
    expect(await code('hebrew', '1 Adar beth 5783'), 'error_calendar_date');
    expect(await code('islamic', '1.1.0'), 'error_calendar_date');
    expect(await code('julian_date', '2000-01-01'), 'error_calendar_number');
    expect(await code('julian_date', '-1'), 'error_calendar_range');
    expect(await code('julian_date', '100000000'), 'error_calendar_range');
    expect(await code('gregorian', '-5000-01-01'), 'error_calendar_range');
    expect(await code('excel', '60'), 'error_calendar_excel_60');
    expect(await code('excel', '0'), 'error_calendar_range');
  });

  test('Vor dem Beginn eines Kalenders', () async {
    final result = await _run({'date': '0001-01-01', 'calendar': 'julian'});
    expect(result['dates islamic'], 'dates_calendar.before');
    expect(result['dates coptic'], 'dates_calendar.before');
    expect(result['dates hebrew'], '16 Tevet 3761');
    expect(result['day_counts excel'], 'dates_calendar.before');
  });
}
