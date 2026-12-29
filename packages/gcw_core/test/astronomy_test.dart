// Sonne, Mond und Zeit. Erwartete Werte: NOAA Solar Calculator (aus den Tests
// der alten App), Zeiten des US Naval Observatory, Beispiele aus Meeus,
// „Astronomical Algorithms“.
import 'package:gcw_core/domain/astronomy/astronomy.dart';
import 'package:gcw_core/domain/astronomy/rise_set.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _berlin = Coordinate(52.52, 13.405);

void main() {
  Map<String, Object?> at(
    String location,
    String date, [
    Map<String, Object?> more = const {},
  ]) => {'location': location, 'format': 'coords_dec', 'date': date, ...more};

  Map<String, String> cells(ToolOutput output) => {
    for (final [key, value] in (output as TableOutput).rows)
      key.split('.').last: value,
  };

  Matcher closeToTime(DateTime expected, [int seconds = 60]) => predicate(
    (AstroTime? time) =>
        time!.dateTime.difference(expected).inSeconds.abs() <= seconds,
    'höchstens $seconds s neben $expected',
  );

  group('Zeit', () {
    test('Sternzeit', () {
      // Meeus, Beispiel 12.a: 13h 10m 46,1351s.
      final time = AstroTime.of(DateTime.utc(1987, 4, 10));
      expect(
        time.siderealTime,
        closeTo(13 + 10 / 60 + 46.1351 / 3600, 0.01 / 3600),
      );
    });

    test('Tool', () async {
      final values = cells(
        await runOk('astronomy_astrotimes', at('0, 15', '2000-01-01T12:00:00')),
      );
      expect(values['utc'], '2000-01-01 12:00:00');
      expect(values['jd_ut'], '2451545.000000');
      expect(values['jd2000_ut'], '0.000000');
      expect(values['mjd'], '51544.500000');
      expect(values['tjd'], '11544');
      expect(values['mjd2000'], '0.500000');
      expect(double.parse(values['delta_t']!.split(' ').first), closeTo(64, 1));
      expect(values['gast'], '18:41:50');
      expect(values['last'], '19:41:50');
    });

    test('Jahr außerhalb der Reihen', () async {
      final error = await runErr(
        'astronomy_astrotimes',
        at('0, 15', '7000-01-01T12:00:00'),
      );
      expect(error.code, 'error_astronomy_year');
    });
  });

  group('Sonne', () {
    test('Stand', () {
      for (final (place, time, azimuth, altitude) in [
        (
          const Coordinate(52.43115, 13.4337),
          DateTime.utc(2016, 6, 23, 14, 9),
          247.35,
          45.24,
        ),
        (
          const Coordinate(21.3, -157.85),
          DateTime.utc(2025, 3, 19, 22, 53, 42),
          190.01,
          68.24,
        ),
        (
          const Coordinate(-38.13455, 145.371093),
          DateTime.utc(2025, 3, 19, 1, 53, 42),
          13.2,
          51.65,
        ),
      ]) {
        final sun = SkyPosition(SkyBody.sun, place, AstroTime.of(time));
        expect(sun.azimuth, closeTo(azimuth, 0.1));
        expect(sun.altitude, closeTo(altitude, 0.1));
      }
    });

    test('Tool zeigt den Durchmesser in Bogenminuten', () async {
      final values = cells(
        await runOk(
          'astronomy_sunposition',
          at('52.52, 13.405', '2024-01-03T01:00:00', {'zone': 'utc_p0100'}),
        ),
      );
      expect(values['diameter'], '32.52′');
      expect(values['azimuth'], endsWith('°'));
      expect(values['distance_centers'], startsWith('147099'));
    });

    test('Auf- und Untergang in Berlin', () async {
      final values = cells(
        await runOk(
          'astronomy_sunriseset',
          at('52.52, 13.405', '2024-06-21', {'zone': 'utc_p0200'}),
        ),
      );
      expect(values['sunrise'], startsWith('2024-06-21 04:43'));
      expect(values['culmination'], startsWith('2024-06-21 13:08'));
      expect(values['sunset'], startsWith('2024-06-21 21:33'));
      // Im Sommer wird es nicht ganz dunkel. Die alte App nannte hier die
      // Zeiten der ersten dunklen Nacht im August.
      expect(values['astronomical_morning'], '–');
      expect(values['astronomical_evening'], '–');
      expect(values['height'], '60.93°');
    });

    test('Dämmerung nach Mitternacht gehört zum Abend davor', () {
      final start = AstroTime.of(DateTime.utc(2024, 6, 19, 22));
      final times = sunTimes(_berlin, start, [-13.9]);
      expect(times.evenings[-13.9]!.ut, greaterThan(start.ut + 1));
      expect(
        times.mornings[-13.9]!.ut,
        inInclusiveRange(start.ut, start.ut + 1),
      );
    });

    test('Polartag und Polarnacht', () async {
      for (final (date, height) in [
        ('2024-06-21', startsWith('35.')),
        ('2024-12-21', startsWith('-11')),
      ]) {
        final values = cells(
          await runOk('astronomy_sunriseset', at('78.2, 15.6', date)),
        );
        expect(values['sunrise'], '–');
        expect(values['sunset'], '–');
        expect(values['culmination'], startsWith(date));
        expect(values['height'], height);
      }
    });

    test('kurzer Tag am Polarkreis', () {
      final start = AstroTime.of(DateTime.utc(2018, 1, 2, 5));
      const place = Coordinate(67.93267406078013, -63.402790693915435);
      final times = sunTimes(place, start, [null]);
      expect(
        times.mornings[null],
        closeToTime(DateTime.utc(2018, 1, 2, 16, 5, 29), 2),
      );
      expect(
        times.evenings[null],
        closeToTime(DateTime.utc(2018, 1, 2, 16, 30, 18), 2),
      );
    });
  });

  group('Mond', () {
    test('Phase', () async {
      Future<String> phase(String date) async {
        final result = await runOk(
          'astronomy_moonposition',
          at('52.52, 13.405', date),
        ) as SectionsOutput;
        return (result.sections.first.output as TableOutput).rows.single.last;
      }

      expect(await phase('2024-04-08T18:21:00'), '1');
      expect(await phase('2024-04-12T00:00:00'), '2');
      expect(await phase('2024-04-15T19:13:00'), '3');
      expect(await phase('2024-04-19T00:00:00'), '4');
      expect(await phase('2024-04-23T23:49:00'), '5');
      expect(await phase('2024-04-27T12:00:00'), '6');
      expect(await phase('2024-05-01T11:27:00'), '7');
      expect(await phase('2024-05-04T12:00:00'), '8');
      expect(await phase('2024-05-08T03:00:00'), '1');
      final newMoon = AstroTime.of(DateTime.utc(2024, 4, 8, 18, 21));
      expect((moonPhaseAngle(newMoon) + 180) % 360, closeTo(180, 0.02));
      expect(moonIllumination(newMoon), lessThan(0.001));
    });

    test('Aufgang, Höchststand, Untergang', () async {
      final result = await runOk(
        'astronomy_moonriseset',
        at('52.52, 13.405', '2024-04-23', {'zone': 'utc_p0200'}),
      ) as TableOutput;
      final names = [for (final row in result.rows) row.first.split('.').last];
      expect(names.first, 'moonrise');
      expect(names.last, 'moonset');
      final times = [for (final row in result.rows) row.last];
      expect(times, [...times]..sort());
    });

    test('am Pol bricht nichts ab', () {
      final start = AstroTime.of(DateTime.utc(2024, 4, 23));
      for (var day = 0; day < 28; day++) {
        final events = moonEvents(const Coordinate(89, 0), start.plus(day * 1));
        expect(events, isNotEmpty);
      }
    });
  });

  group('Jahreszeiten', () {
    test('2024', () {
      for (final (quarter, expected) in [
        DateTime.utc(2024, 3, 20, 3, 6),
        DateTime.utc(2024, 6, 20, 20, 51),
        DateTime.utc(2024, 9, 22, 12, 44),
        DateTime.utc(2024, 12, 21, 9, 20),
      ].indexed) {
        expect(seasonStart(2024, quarter), closeToTime(expected));
      }
      expect(
        earthApsis(2024, nearest: true).time,
        closeToTime(DateTime.utc(2024, 1, 3, 0, 39), 1800),
      );
      expect(
        earthApsis(2024, nearest: false).time,
        closeToTime(DateTime.utc(2024, 7, 5, 5, 6), 1800),
      );
    });

    test('Perihel bleibt auch in alten Jahren das Perihel', () async {
      for (final year in [-1000, 1000, 1500, 2024, 3000]) {
        final near = earthApsis(year, nearest: true).distance;
        final far = earthApsis(year, nearest: false).distance;
        expect(near, lessThan(1));
        expect(far, greaterThan(1));
      }
      final result =
          await runOk('astronomy_seasons', {'year': 1000}) as SectionsOutput;
      expect(result.sections, hasLength(3));
    });
  });

  group('Schattenlänge', () {
    test('mittags nach Norden', () async {
      final values = at('52.52, 13.405', '2024-06-21T11:08:00', {
        'height': 100.0,
      });
      final [length, bearing, tip, _, map] = [
        for (final section
            in (await runOk('shadowlength', values) as SectionsOutput).sections)
          section.output,
      ];
      expect(double.parse((length as TextOutput).value), closeTo(55.6, 0.1));
      expect(
        (double.parse((bearing as TextOutput).value) + 180) % 360,
        closeTo(180, 1),
      );
      expect((tip as CoordinateOutput).coordinate.latitude, greaterThan(52.52));
      expect(map, isA<MapOutput>());
    });

    test('kein Schatten in der Nacht, keine negative Höhe', () async {
      expect(
        (await runErr(
          'shadowlength',
          at('52.52, 13.405', '2024-06-21T00:00:00', {'height': 100.0}),
        )).code,
        'error_no_shadow',
      );
      expect(
        (await runErr(
          'shadowlength',
          at('52.52, 13.405', '2024-06-21T11:00:00', {'height': -1.0}),
        )).code,
        'error_measures_negative',
      );
    });
  });
}
