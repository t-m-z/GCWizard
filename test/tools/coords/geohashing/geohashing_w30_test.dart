import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/coords/geohashing/logic/geohashing.dart';

void main() {
  group("Geohashing.w30RuleNecessary:", () {
    for (var (date, longitude, expected) in [
      ('2005-05-26', 13, false),
      ('2008-05-26', 13, false),
      ('2008-05-27', 13, true),
      ('2008-05-27', -111, false),
    ]) {
      test('date: $date, longitude: $longitude', () {
        expect(w30RuleNecessary(Geohashing(DateTime.parse(date), 52, longitude)), expected);
      });
    }
  });
}
