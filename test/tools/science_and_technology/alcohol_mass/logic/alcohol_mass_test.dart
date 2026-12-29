import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/alcohol_mass/logic/alcohol_mass.dart';

void main() {
  // https://de.wikipedia.org/wiki/Blutalkoholkonzentration, 80 g alcohol
  group('alcohol_mass.bloodAlcohol:', () {
    test('Seidl', () {
      expect(bloodAlcoholInPermilleWidmarkSeidl(BloodAlcoholGender.MEN, 80, 80, 180), closeTo(1 / 0.76416, 1e-9));
      expect(bloodAlcoholInPermilleWidmarkSeidl(BloodAlcoholGender.WOMEN, 80, 80, 180), closeTo(1 / 0.60043, 1e-9));
    });

    test('Watson', () {
      expect(bloodAlcoholInPermilleWidmarkWatson(BloodAlcoholGender.MEN, 80, 80, 180, 40),
          closeTo(80 * 0.8 / (1.055 * 44.8686), 1e-9));
    });

    test('Eicker agrees with Watson at the age of 33', () {
      expect(bloodAlcoholInPermilleWidmarkWatsonEicker(BloodAlcoholGender.WOMEN, 50, 60, 165, 33),
          closeTo(bloodAlcoholInPermilleWidmarkWatson(BloodAlcoholGender.WOMEN, 50, 60, 165, 33)!, 0.001));
    });
  });
}
