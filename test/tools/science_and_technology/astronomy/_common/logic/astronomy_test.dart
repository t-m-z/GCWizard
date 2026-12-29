import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/_common/logic/external_libs/cosinekitty.astronomy/astronomy.dart'
    hide RiseSetType;
import 'package:gc_wizard/tools/science_and_technology/astronomy/_common/logic/rise_set.dart';
import 'package:gc_wizard/utils/complex_return_types.dart';
import 'package:latlong2/latlong.dart';

void main() {
  const berlin = LatLng(52.52, 13.405);

  group('Astronomy.seasons:', () {
    for (var year in [-1000, 1000, 1500, 1891, 2024]) {
      test('perihelion is nearer than aphelion: $year', () {
        var seasons = SeasonsUTC(year);
        expect(seasons.perihelion.distanceAu, lessThan(1));
        expect(seasons.aphelion.distanceAu, greaterThan(1));
      });
    }
  });

  group('Astronomy.riseSet:', () {
    test('rise, culmination and set in Berlin', () {
      var day = DateTimeUTCwithTZ(dateTimeUtc: DateTime.utc(2024, 6, 20, 22), timezoneOffset: const Duration(hours: 2));
      var actual = getRiseSetsAtDay(sunRiseSetUTC(berlin, day.dateTimeUtc), day, strict: true);
      expect(actual.map((e) => e.$1), [RiseSetType.RISE, RiseSetType.CULMINATION, RiseSetType.SET]);
    });

    test('no crash near the poles', () {
      for (var coords in const [LatLng(78.2, 15.6), LatLng(89, 0), LatLng(-90, 0)]) {
        for (var month = 1; month <= 12; month++) {
          var day = DateTimeUTCwithTZ(dateTimeUtc: DateTime.utc(2024, month, 21), timezoneOffset: Duration.zero);
          getRiseSetsAtDay(sunRiseSetUTC(coords, day.dateTimeUtc), day, strict: true);
          getRiseSetsAtDay(moonRiseSetUTC(coords, day.dateTimeUtc), day);
        }
      }
      expect(sunRiseSetUTC(const LatLng(78.2, 15.6), DateTime.utc(2024, 6, 21)).rises, isEmpty);
    });
  });

  group('Astronomy.twilights:', () {
    test('winter', () {
      var actual = TwilightsUTC(berlin, DateTime.utc(2024, 12, 20, 23));
      for (var time in [actual.astronomicalMorning!, actual.astronomicalEvening!]) {
        expect(time.day, 21);
        // SunPosition adds about 0.52 degrees for the refraction, twilights are defined without it
        expect(SunPosition(berlin, time).altitudeDeg, closeTo(-18 + 0.52, 0.05));
      }
    });

    test('no astronomical twilight in summer', () {
      var actual = TwilightsUTC(berlin, DateTime.utc(2024, 6, 20, 22));
      expect(actual.astronomicalMorning, null);
      expect(actual.astronomicalEvening, null);
      expect(actual.nauticalMorning, isNotNull);
      expect(actual.civilMorning, isNotNull);
      expect(actual.civilEvening, isNotNull);
    });
  });

  group('Astronomy.astroTime:', () {
    test('days since J2000.0', () {
      expect(AstroTime(const LatLng(0, 0), DateTime.utc(2000, 1, 1, 12)).julianDateJD2000, 0);
    });
  });
}
