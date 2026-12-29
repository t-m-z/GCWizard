import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/logic/calendar_constants.dart';
import 'package:gc_wizard/tools/science_and_technology/maya_calendar/logic/maya_calendar.dart';
import 'package:gc_wizard/utils/datetime_utils.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/logic/calendar.dart';

void main() {

  group("DateTimeUtils.JulianDateToModifiedJulianDateTo:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'jd' : 0.0, 'round':  true, 'expectedOutput' : -2400000.5},
      {'jd' : 2400000.5, 'round':  true, 'expectedOutput' : 0.0},
      {'jd' : 12345678901234.0, 'round':  true, 'expectedOutput' : 12345676501233.5},
      {'jd' : 99999999999999.0, 'round':  true, 'expectedOutput' : 99999997599998.5},
      {'jd' : -99999999999999.0, 'round':  true, 'expectedOutput' : -100000002399999.5},
    ];

    for (var elem in _inputsToExpected) {
      test('jd: ${elem['jd']}', () {
        var _actual = JulianDateToModifedJulianDate(elem['jd'] as double);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("DateTimeUtils.ModifedJulianDateToJulianDate:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'jd' : 0.0, 'round':  true, 'expectedOutput' : 2400000.5},
      {'jd' : -2400000.5, 'round':  true, 'expectedOutput' : 0.0},
      {'jd' : 12345678901234.0, 'round':  true, 'expectedOutput' : 12345681301234.5},
      {'jd' : 99999999999999.0, 'round':  true, 'expectedOutput' : 100000002399999.5},
      {'jd' : -99999999999999.0, 'round':  true, 'expectedOutput' : -99999997599998.5},
    ];

    for (var elem in _inputsToExpected) {
      test('jd: ${elem['jd']}', () {
        var _actual = ModifedJulianDateToJulianDate(elem['jd'] as double);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("DayCalculator.www.aoi.uzh.ch.JulianDateToPersianYazdegardCal:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'jd' : 2459363.0, 'expectedOutput' : DateTime(1390, 11, 16)},
      {'jd' : 12345678901234.0, 'expectedOutput' : null},
      {'jd' : 99999999999999.0, 'expectedOutput' : null},
      {'jd' : -99999999999999.0, 'expectedOutput' : null},
    ];

    for (var elem in _inputsToExpected) {
      test('jd: ${elem['jd']}', () {
        var _actual = JulianDateToPersianYazdegardCalendar(elem['jd'] as double);
        if (_actual == null || elem['expectedOutput'] == null) {
          expect(_actual, elem['expectedOutput']);
        } else {
          expect(_actual.day, (elem['expectedOutput'] as DateTime).day);
          expect(_actual.month, (elem['expectedOutput'] as DateTime).month);
          expect(_actual.year, (elem['expectedOutput'] as DateTime).year);
        }
      });
    }
  });

  group("DayCalculator.www.aoi.uzh.ch.JulianDateToHebrewCal:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'jd' : 2459363.0, 'expectedOutput' : DateTime(5781, 9, 17)},
      {'jd' : 12345678901234.0, 'expectedOutput' : null},
      {'jd' : 99999999999999.0, 'expectedOutput' : null},
      {'jd' : -99999999999999.0, 'expectedOutput' : null},
    ];

    for (var elem in _inputsToExpected) {
      test('jd: ${elem['jd']}', () {
        var _actual = JulianDateToHebrewCalendar(elem['jd'] as double);
        if (_actual == null || elem['expectedOutput'] == null) {
          expect(_actual, elem['expectedOutput']);
        } else {
          expect(_actual.day, (elem['expectedOutput'] as DateTime).day);
          expect(_actual.month, (elem['expectedOutput'] as DateTime).month);
          expect(_actual.year, (elem['expectedOutput'] as DateTime).year);
        }
      });
    }
  });

  group("DayCalculator.www.aoi.uzh.ch.JulianDateToIslamicCal:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'jd' : 2459363.0, 'expectedOutput' : DateTime(1442, 10, 16)},
      {'jd' : 12345678901234.0, 'expectedOutput' : null},
      {'jd' : 99999999999999.0, 'expectedOutput' : null},
      {'jd' : -99999999999999.0, 'expectedOutput' : null},
    ];

    for (var elem in _inputsToExpected) {
      test('jd: ${elem['jd']}', () {
        var _actual = JulianDateToIslamicCalendar(elem['jd'] as double);
        if (_actual == null || elem['expectedOutput'] == null) {
          expect(_actual, elem['expectedOutput']);
        } else {
          expect(_actual.day, (elem['expectedOutput'] as DateTime).day);
          expect(_actual.month, (elem['expectedOutput'] as DateTime).month);
          expect(_actual.year, (elem['expectedOutput'] as DateTime).year);
        }
      });
    }
  });

  group("DateTimeUtils.www.aoi.uzh.ch.JulianDateToCopticCal:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'jd' : 2459363.0, 'expectedOutput' : DateTime(1737, 9, 20)},
      {'jd' : 12345678901234.0, 'expectedOutput' : null},
      {'jd' : 99999999999999.0, 'expectedOutput' : null},
      {'jd' : -99999999999999.0, 'expectedOutput' : null},
    ];

    for (var elem in _inputsToExpected) {
      test('jd: ${elem['jd']}', () {
        var _actual = JulianDateToCopticCalendar(elem['jd'] as double);
        if (_actual == null || elem['expectedOutput'] == null) {
          expect(_actual, elem['expectedOutput']);
        } else {
          expect(_actual.day, (elem['expectedOutput'] as DateTime).day);
          expect(_actual.month, (elem['expectedOutput'] as DateTime).month);
          expect(_actual.year, (elem['expectedOutput'] as DateTime).year);
        }
      });
    }
  });

  group("Calendar.every day exists exactly once:", () {
    final systems = {
      CalendarSystem.ISLAMICCALENDAR: (JulianDateToIslamicCalendar, IslamicCalendarToJulianDate),
      CalendarSystem.PERSIANYAZDEGARDCALENDAR: (JulianDateToPersianYazdegardCalendar, PersianYazdegardCalendarToJulianDate),
      CalendarSystem.COPTICCALENDAR: (JulianDateToCopticCalendar, CopticCalendarToJulianDate),
      CalendarSystem.HEBREWCALENDAR: (JulianDateToHebrewCalendar, HebrewCalendarToJulianDate),
    };
    systems.forEach((system, convert) {
      test('$system', () {
        for (var day = 2451545; day < 2470000; day++) {
          final date = convert.$1(day - 0.5)!;
          expect(convert.$2(date), day);
          expect(monthNames(system, date.year)[date.month], isNotNull);
        }
      });
    });
  });

  group("Calendar.known dates:", () {
    String hebrew(double jd) {
      final date = JulianDateToHebrewCalendar(jd)!;
      return '${date.day} ${monthNames(CalendarSystem.HEBREWCALENDAR, date.year)[date.month]} ${date.year}';
    }

    test('Hebrew', () {
      expect(hebrew(gregorianCalendarToJulianDayNumber(DateTime(2023, 9, 16))), '1 Tishri 5784');
      expect(hebrew(gregorianCalendarToJulianDayNumber(DateTime(2024, 3, 24))), '14 Adar beth 5784');
      expect(hebrew(gregorianCalendarToJulianDayNumber(DateTime(2024, 10, 2))), '29 Elul 5784');
      expect(hebrew(gregorianCalendarToJulianDayNumber(DateTime(2023, 3, 7))), '14 Adar 5783');
    });

    test('Coptic 13th month', () {
      final date = JulianDateToCopticCalendar(gregorianCalendarToJulianDayNumber(DateTime(2023, 9, 11)))!;
      expect(date.toString(), '6.13.1739');
    });

    test('Excel', () {
      for (final day in [1, 59, 61, 46385]) {
        expect(JulianDateToExcelTimestamp(ExcelTimestampToJulianDate(day)), day.toString());
      }
    });

    test('Potrzebie', () {
      final output = JulianDateToPotrzebieCalendar(PotrzebieCalendarToJulianDate(DateTime(201, 2, 7)))!;
      expect([output.date.year, output.date.month, output.date.day, output.suffix], [201, 2, 7, 'C.M.']);
      expect(PotrzebieCalendarToJulianDate(DateTime(0, 1, 1)), 2434287);
    });

    test('Weekday names', () {
      final monday = Weekday(gregorianCalendarToJulianDayNumber(DateTime(2026, 12, 28)));
      expect(WEEKDAY_HEBREW[monday], 'Jom Scheni');
      expect(WEEKDAY_ISLAMIC[monday], 'yaum al-ithnayna');
      expect(WEEKDAY_PERSIAN[monday], 'do – Schambé');
    });

    test('Haab', () {
      expect(MayaLongCountToHaab([13, 0, 0, 0, 0]), '3 Kankin');
      expect(MayaLongCountToHaab([17]), '0 Pop');
      expect(MayaLongCountToHaab([16]), '4 Uayeb');
    });

    test('Formatting', () async {
      await initializeDateFormatting();
      expect(formatCustomDate(1739, 'Epagomenai', 6, 'de'), '6. Epagomenai 1739');
      expect(formatCustomDate(1390, 'Esfand', 35, 'en'), 'Esfand 35, 1390');
    });
  });
}
