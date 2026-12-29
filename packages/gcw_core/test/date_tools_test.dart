// Datum und Zeit, Ostern, Hochzeitstage, Tierkreis: Fälle der alten Tests und
// die Berichtigungen.
import 'package:gcw_core/domain/dates/dates.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/texts_en.g.dart' as en;
import 'package:gcw_core/tools/misc/wedding_anniversaries/anniversaries.dart';
import 'package:gcw_core/tools/misc/zodiac/signs.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

List<String> _parts(ToolOutput output) => switch (output) {
  SectionsOutput(:final sections) => [
    for (final section in sections) ..._parts(section.output),
  ],
  TableOutput(:final rows) => [for (final row in rows) row.join('|')],
  _ => [output.copy!],
};

Future<List<String>> _run(String id, Map<String, Object?> values) async =>
    _parts(await runOk(id, values));

Future<String> _code(String id, Map<String, Object?> values) async =>
    (await runErr(id, values)).code;

void main() {
  test('Datumsfeld ohne Uhrzeit', () {
    final date = DateTime.utc(2024, 2, 29);
    for (final text in ['2024-02-29', ' 2024-02-29T13:14:15']) {
      expect(parseDate(text), date);
    }
    for (final text in ['2023-02-29', '29.02.2024', '']) {
      expect(parseDate(text), isNull);
    }
    expect(parseDate('-0044-03-15'), DateTime.utc(-44, 3, 15));
  });

  test('Wochentag', () async {
    expect(await _run('dates_weekday', {'date': '2026-12-29'}), [
      'dates.weekday_2',
    ]);
    expect(await _run('dates_weekday', {'date': '1969-07-20'}), [
      'dates.weekday_7',
    ]);
    expect(
      await _code('dates_weekday', {'date': '2023-02-29'}),
      'error_field_date',
    );
  });

  group('Kalenderwoche', () {
    const cases = {
      '2003-12-28': ('2003 52', '2004 1'),
      '2003-12-29': ('2004 1', '2004 1'),
      '2004-01-04': ('2004 1', '2004 2'),
      '2006-12-31': ('2006 52', '2007 1'),
      '2015-12-31': ('2015 53', '2016 1'),
      '2016-01-03': ('2015 53', '2016 2'),
      '2016-12-26': ('2016 52', '2016 53'),
      '2017-01-01': ('2016 52', '2017 1'),
      '2021-12-25': ('2021 51', '2021 52'),
      '2021-12-26': ('2021 51', '2022 1'),
      '2024-10-27': ('2024 43', '2024 44'),
    };
    for (final MapEntry(key: date, value: (iso, us)) in cases.entries) {
      test(date, () async {
        for (final (system, expected) in [('iso', iso), ('us', us)]) {
          final [week, year] = await _run('dates_calendarweek', {
            'date': date,
            'system': system,
          });
          expect('$year $week', expected);
          // Zurück: Der Tag liegt in der Woche.
          final [start, end] = await _run('dates_calendarweek', {
            'mode': 'decode',
            'year': int.parse(year),
            'week': int.parse(week),
            'system': system,
          });
          expect(start.compareTo(date), lessThanOrEqualTo(0));
          expect(end.compareTo(date), greaterThanOrEqualTo(0));
        }
      });
    }

    test('Woche 53 nur, wenn das Jahr sie hat', () async {
      Future<RunEvent> week53(int year) => runTool('dates_calendarweek', {
        'mode': 'decode',
        'year': year,
        'week': 53,
      });
      expect(await week53(2015), isA<RunDone>());
      expect(await week53(2016), isA<RunError>());
    });
  });

  group('Tag des Jahres', () {
    // Jahr, Tag → Datum, Wochentag, ISO-Woche, Sonntag = 1, Woche ab 1. Januar
    const cases = {
      (2022, 60): ('2022-03-01', 2, 9, 3, 10),
      (2022, 58): ('2022-02-27', 7, 8, 1, 10),
      (2022, 57): ('2022-02-26', 6, 8, 7, 9),
      (2020, 366): ('2020-12-31', 4, 53, 5, 53),
      (2020, 367): ('2021-01-01', 5, 53, 6, 1),
      (2022, 0): ('2021-12-31', 5, 52, 6, 53),
      // Hier war die alte App eine Woche daneben.
      (2023, 1): ('2023-01-01', 7, 52, 1, 1),
      (2025, 6): ('2025-01-06', 1, 2, 2, 2),
    };
    for (final MapEntry(key: (year, day), value: expected) in cases.entries) {
      test('$year/$day', () async {
        final (date, weekday, iso, sunday, week) = expected;
        final rest = [
          'dates.weekday_$weekday',
          'dates_day_of_the_year.iso|$weekday|$iso',
          'dates_day_of_the_year.sunday|$sunday|$week',
        ];
        expect(
          await _run('dates_day_of_the_year', {
            'mode': 'decode',
            'year': year,
            'day': day,
          }),
          [date, ...rest],
        );
        final back = await _run('dates_day_of_the_year', {'date': date});
        expect(back.skip(1), rest);
        if (date.startsWith('$year')) expect(back.first, '$day');
      });
    }
  });

  test('Tage zwischen zwei Daten', () async {
    // Endtag → Tage mit (beiden, nur Ende, nur Start, keinem)
    for (final (start, end, expected) in [
      ('2020-10-16', '2020-10-16', [1, 1, 1, 0]),
      ('2020-10-16', '2020-10-17', [2, 1, 1, 0]),
      ('2020-10-18', '2020-10-16', [3, 2, 2, 1]),
      ('2019-03-30', '2019-04-02', [4, 3, 3, 2]), // Zeitumstellung
    ]) {
      final days = [
        for (final (countStart, countEnd) in [
          (true, true),
          (false, true),
          (true, false),
          (false, false),
        ])
          (await _run('dates_daycalculator', {
            'start': start,
            'end': end,
            'count_start': countStart,
            'count_end': countEnd,
          })).first,
      ];
      expect(days, [for (final n in expected) 'dates.days|$n']);
    }
    expect(
      await _run('dates_daycalculator', {
        'start': '2020-01-01',
        'end': '2020-01-02',
      }),
      [
        'dates.days|2',
        'dates.hours|48',
        'dates.minutes|2880',
        'dates.seconds|172800',
      ],
    );
  });

  test('Zeitdauern', () async {
    for (final (first, operation, second, expected) in [
      ('1:12:30:00', 'add', '0:11:30:00', '2:00:00:00'),
      ('90:00', 'add', '0', '0:01:30:00'),
      ('0:00:00:10', 'subtract', '0:00:01:00', '-0:00:00:50'),
      ('-0:00:00:50', 'add', '60', '0:00:00:10'),
      ('10', 'subtract', '−5', '0:00:00:15'),
    ]) {
      expect(
        await _run('dates_timecalculator', {
          'first': first,
          'operation': operation,
          'second': second,
        }),
        [expected],
      );
    }
    for (final text in ['', 'abc', '1:2:3:4:5', '1.5']) {
      expect(
        await _code('dates_timecalculator', {'first': text}),
        'error_duration',
      );
    }
  });

  test('Zeit umrechnen', () async {
    expect(await _run('time_converter', {'hours': 12.0}), [
      'dates.weeks|0.0714285714286',
      'dates.days|0.5',
      'dates.hours|12',
      'dates.minutes|720',
      'dates.seconds|43200',
    ]);
    expect(
      (await _run('time_converter', {
        'hours': 3.0,
        'minutes': 9.0,
        'seconds': 22.5472,
      })).last,
      'dates.seconds|11362.5472',
    );
    // Die alte App zählte bei negativen Kommazahlen eine Einheit zu viel ab.
    expect(
      (await _run('time_converter', {'days': -1.5}))[1],
      'dates.days|-1.5',
    );
  });

  group('Ostern', () {
    test('Datum', () async {
      for (final (year, date) in [
        (1583, '1583-04-10'),
        (1961, '1961-04-02'),
        (2024, '2024-03-31'),
        (2027, '2027-03-28'),
        (2038, '2038-04-25'),
      ]) {
        expect(await _run('astronomy_easter_easterdate', {'year': year}), [
          date,
        ]);
      }
    });

    test('Jahre', () async {
      expect(await _run('astronomy_easter_easteryears', {}), [
        [
          for (var year = 1583; year <= 3042; year++)
            if (formatDate(easterSunday(year)).endsWith('-03-22')) year,
        ].join('\n'),
      ]);
      final april25 = await _run('astronomy_easter_easteryears', {
        'month': 'april',
        'day': 25,
      });
      expect(april25.single.split('\n'), containsAll(['1943', '2038']));
      for (final (month, day) in [('march', 21), ('april', 26)]) {
        expect(
          await _code('astronomy_easter_easteryears', {
            'month': month,
            'day': day,
          }),
          'error_easter_day',
        );
      }
    });
  });

  test('Hochzeitstage: jedes Land, jeder Name hat einen Text', () async {
    for (final country in anniversaries.keys) {
      for (final row in await _run('wedding_anniversaries', {
        'country': country,
      })) {
        expect(en.texts, contains(row.split('|').last));
      }
    }
    final german = await _run('wedding_anniversaries', {});
    expect(german, contains('25|wedding_anniversaries.silver'));
    expect(german, contains('12.5|wedding_anniversaries.parsley'));
  });

  group('Tierkreis', () {
    test('jede Ansicht hat Texte', () async {
      final field = toolDefinitions
          .firstWhere((tool) => tool.id == 'zodiac')
          .body
          .fields
          .single;
      for (final view in (field.kind as ChoiceFieldKind).options) {
        for (final row in await _run('zodiac', {'view': view.id})) {
          for (final cell in row.split('|')) {
            if (int.tryParse(cell) == null) expect(en.texts, contains(cell));
          }
        }
      }
    });

    test('Skorpion mit dem Schlangenträger', () async {
      final rows = await _run('zodiac', {'view': 'scorpio'});
      expect(rows, contains('zodiac.house|8'));
      expect(rows, contains('zodiac.other_planet|zodiac.jupiter'));
      expect(rows, contains('zodiac.ophiuchus|zodiac.ophiuchus_astronomical'));
      expect(
        en.texts['zodiac.ophiuchus_astronomical'],
        isNot(en.texts['zodiac.scorpio_astronomical']),
      );
      expect(zodiacSigns, hasLength(12));
    });
  });
}
