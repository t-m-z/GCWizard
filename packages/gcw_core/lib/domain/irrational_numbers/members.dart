/// Quelle der Nachkommastellen je Zahl (TOOL-013, EXT-037).
///
/// ID und Textschlüssel stehen in `members_data.dart`. Ein Test hält beide
/// Seiten gleich. Fünf Zahlen liegen als Datei vor, die anderen folgen daraus.
library;

import 'decimals.dart';

const _assets = 'lib/domain/irrational_numbers/assets';

const Map<String, IrrationalNumber> irrationalNumbers = {
  'pi': IrrationalNumber('$_assets/pi.txt'),
  'tau': IrrationalNumber('$_assets/pi.txt', times: 2),
  'pau': IrrationalNumber('$_assets/pi.txt', times: 3, dividedBy: 2),
  'e': IrrationalNumber('$_assets/e.txt'),
  'phi': IrrationalNumber('$_assets/phi.txt'),
  // 1 + √2 und 2 × Φ − 1: Ganze Zahlen ändern die Nachkommastellen nicht.
  'silver_ratio': IrrationalNumber('$_assets/sqrt2.txt'),
  'sqrt_2': IrrationalNumber('$_assets/sqrt2.txt'),
  'sqrt_3': IrrationalNumber('$_assets/sqrt3.txt'),
  'sqrt_5': IrrationalNumber('$_assets/phi.txt', times: 2),
};
