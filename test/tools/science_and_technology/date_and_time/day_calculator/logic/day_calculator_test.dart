import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/date_and_time/day_calculator/logic/day_calculator.dart';

/// Offset change between start and end that the expected values contain (Europe/Berlin).
Duration _berlinOffsetChange(DateTime start, DateTime end) {
  if (start.year != 2019) return Duration.zero;
  return Duration(hours: start.month == 3 ? 1 : -1);
}

DayCalculatorOutput _localExpectation(DayCalculatorOutput berlin, DateTime start, DateTime end) {
  var localOffsetChange = end.timeZoneOffset - start.timeZoneOffset;
  var seconds = berlin.seconds + (_berlinOffsetChange(start, end) - localOffsetChange).inSeconds;
  return DayCalculatorOutput(berlin.days, seconds ~/ 3600, seconds ~/ 60, seconds);
}

void main() {
  group("DayCalculator.calculateDayDifference:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 16), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 16), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 16), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 16), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(0, 0, 0, 0)},

      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 17), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(2, 48, 2880, 172800)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 17), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 17), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 17), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(0, 0, 0, 0)},

      {'start' : DateTime(2020, 10, 17), 'end': DateTime(2020, 10, 16), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(2, 48, 2880, 172800)},
      {'start' : DateTime(2020, 10, 17), 'end': DateTime(2020, 10, 16), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 17), 'end': DateTime(2020, 10, 16), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},
      {'start' : DateTime(2020, 10, 17), 'end': DateTime(2020, 10, 16), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(0, 0, 0, 0)},

      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 18), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(3, 72, 4320, 259200)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 18), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(2, 48, 2880, 172800)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 18), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(2, 48, 2880, 172800)},
      {'start' : DateTime(2020, 10, 16), 'end': DateTime(2020, 10, 18), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},

      {'start' : DateTime(2020, 10, 18), 'end': DateTime(2020, 10, 16), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(3, 72, 4320, 259200)},
      {'start' : DateTime(2020, 10, 18), 'end': DateTime(2020, 10, 16), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(2, 48, 2880, 172800)},
      {'start' : DateTime(2020, 10, 18), 'end': DateTime(2020, 10, 16), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(2, 48, 2880, 172800)},
      {'start' : DateTime(2020, 10, 18), 'end': DateTime(2020, 10, 16), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 24, 1440, 86400)},

      // Daylight saving days. The expected hours/minutes/seconds are valid for Europe/Berlin;
      // _localExpectation() transfers them to the time zone of the test machine.
      {'start' : DateTime(2019, 03, 31), 'end': DateTime(2019, 04, 01), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(2, 47, 2820, 169200)},
      {'start' : DateTime(2019, 03, 31), 'end': DateTime(2019, 04, 01), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(1, 23, 1380, 82800)},
      {'start' : DateTime(2019, 03, 31), 'end': DateTime(2019, 04, 01), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 23, 1380, 82800)},
      {'start' : DateTime(2019, 03, 31), 'end': DateTime(2019, 04, 01), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(0, -1, -60, -3600)},

      {'start' : DateTime(2019, 03, 30), 'end': DateTime(2019, 04, 02), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(4, 95, 5700, 342000)},
      {'start' : DateTime(2019, 03, 30), 'end': DateTime(2019, 04, 02), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(3, 71, 4260, 255600)},
      {'start' : DateTime(2019, 03, 30), 'end': DateTime(2019, 04, 02), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(3, 71, 4260, 255600)},
      {'start' : DateTime(2019, 03, 30), 'end': DateTime(2019, 04, 02), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(2, 47, 2820, 169200)},

      {'start' : DateTime(2019, 10, 27), 'end': DateTime(2019, 10, 28), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(2, 49, 2940, 176400)},
      {'start' : DateTime(2019, 10, 27), 'end': DateTime(2019, 10, 28), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(1, 25, 1500, 90000)},
      {'start' : DateTime(2019, 10, 27), 'end': DateTime(2019, 10, 28), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(1, 25, 1500, 90000)},
      {'start' : DateTime(2019, 10, 27), 'end': DateTime(2019, 10, 28), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(0, 1, 60, 3600)},

      {'start' : DateTime(2019, 10, 26), 'end': DateTime(2019, 10, 29), 'countStart': true, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(4, 97, 5820, 349200)},
      {'start' : DateTime(2019, 10, 26), 'end': DateTime(2019, 10, 29), 'countStart': false, 'countEnd': true, 'expectedOutput' : DayCalculatorOutput(3, 73, 4380, 262800)},
      {'start' : DateTime(2019, 10, 26), 'end': DateTime(2019, 10, 29), 'countStart': true, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(3, 73, 4380, 262800)},
      {'start' : DateTime(2019, 10, 26), 'end': DateTime(2019, 10, 29), 'countStart': false, 'countEnd': false, 'expectedOutput' : DayCalculatorOutput(2, 49, 2940, 176400)},
    ];

    for (var elem in _inputsToExpected) {
      test('start: ${elem['start']}, end: ${elem['end']}, countStart: ${elem['countStart']}, countEnd: ${elem['countEnd']}', () {
        var _expected = _localExpectation(elem['expectedOutput'] as DayCalculatorOutput, elem['start'] as DateTime, elem['end'] as DateTime);
        var _actual = calculateDayDifferences(elem['start'] as DateTime, elem['end'] as DateTime, countStart: elem['countStart'] as bool, countEnd: elem['countEnd'] as bool);

        expect(_actual.days, _expected.days);
        expect(_actual.hours, _expected.hours);
        expect(_actual.minutes, _expected.minutes);
        expect(_actual.seconds, _expected.seconds);
      });
    }
  });
}