/// Beitrag zum Erweiterungspunkt „Konstanten“ (EXT-039).
///
/// Eine neue Konstante ist **ein Datensatz** hier. Ein anderes Tool (z. B.
/// „Irrationale Zahlen“) kann eine eigene Datei `contrib/constants.dart`
/// anlegen; der Generator sammelt beide, das Konstanten-Tool zeigt alle.
library;

import '../../../../src/constants.dart';

const List<ConstantInfo> constantsContributions = [
  ConstantInfo(
    'pi',
    'constant.pi',
    group: 'mathematical',
    symbol: 'π',
    value: '3.14159265358979323846',
  ),
  ConstantInfo(
    'e',
    'constant.e',
    group: 'mathematical',
    symbol: 'e',
    value: '2.71828182845904523536',
  ),
  ConstantInfo(
    'speed_of_light',
    'constant.speed_of_light',
    group: 'physical',
    symbol: 'c',
    value: '299792458',
    unit: 'm/s',
  ),
  ConstantInfo(
    'avogadro',
    'constant.avogadro',
    group: 'physical',
    symbol: 'N_A',
    value: '6.02214076 × 10^23',
    unit: '1/mol',
  ),
];
