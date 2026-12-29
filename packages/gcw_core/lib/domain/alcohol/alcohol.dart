/// Alkohol in Getränken und im Blut (ARC-027).
///
/// Quelle: https://de.wikipedia.org/wiki/Blutalkoholkonzentration
library;

/// Dichte von Ethanol in g/ml.
const _ethanolDensity = 0.78924;

/// Dichte des Blutes in g/ml und Anteil des Wassers daran.
const _bloodDensity = 1.055;
const _bloodWater = 0.8;

/// [abv] ist der Alkoholgehalt in Volumenprozent.
double alcoholGrams(double milliliters, double abv) =>
    milliliters * abv / 100 * _ethanolDensity;

double alcoholMilliliters(double grams, double abv) =>
    grams / (abv / 100 * _ethanolDensity);

double alcoholByVolume(double grams, double milliliters) =>
    100 * grams / (milliliters * _ethanolDensity);

enum Drinker { men, women, children }

/// Eine Person: Gewicht in kg, Größe in cm, Alter in Jahren.
typedef Body = ({Drinker drinker, double weight, double height, int age});

/// Blutalkohol in Promille je Verfahren, kleinster und größter Wert. `null`,
/// wo Größe oder Alter fehlen oder die Formel nicht passt.
Map<String, (double, double)?> bloodAlcohol(double grams, Body body) {
  final (:drinker, weight: w, height: h, :age) = body;
  (double, double)? permille(double? ratio) => ratio == null || ratio <= 0
      ? null
      : (grams / (w * ratio), grams / (w * ratio));
  double? ifHeight(double ratio) => h > 0 ? ratio : null;
  // Watson und Eicker berechnen das Wasser im Körper in Litern.
  double? ofWater(double liters) =>
      h > 0 && age > 0 ? _bloodDensity * liters / (_bloodWater * w) : null;
  final (low, high) = switch (drinker) {
    Drinker.men => (0.68, 0.7),
    Drinker.women => (0.55, 0.6),
    Drinker.children => (0.75, 0.8),
  };
  return {
    'Widmark': (grams / (w * high), grams / (w * low)),
    if (drinker == Drinker.men) ...{
      'Widmark/Seidl': permille(
        ifHeight(0.31608 - 0.004821 * w + 0.004632 * h),
      ),
      'Widmark/Ulrich': permille(ifHeight(0.715 - 0.00462 * w + 0.0022 * h)),
      'Widmark/Watson': permille(
        ofWater(2.447 - 0.09516 * age + 0.1074 * h + 0.3362 * w),
      ),
    },
    if (drinker == Drinker.women) ...{
      'Widmark/Seidl': permille(
        ifHeight(0.31223 - 0.006446 * w + 0.004466 * h),
      ),
      'Widmark/Watson': permille(ofWater(-2.097 + 0.1069 * h + 0.2466 * w)),
      'Widmark/Watson/Eicker': permille(
        ofWater(0.203 - 0.07 * age + 0.1069 * h + 0.2466 * w),
      ),
    },
  };
}
