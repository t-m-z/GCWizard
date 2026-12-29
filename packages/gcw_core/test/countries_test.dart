// Ländercodes: Vollständigkeit und Form der Daten, je Mitglied eine Stichprobe.
import 'package:gcw_core/domain/countries/countries.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<List<String>>> rows(String member) async =>
      (await runOk('countries', {'member': member}) as TableOutput).rows;

  // Anzahl: alte App; Diplomatenkennzeichen zusätzlich Schweden und Singapur.
  for (final (member, count, sample) in const [
    ('callingcode', 259, ['common_country_Germany', '+49']),
    ('callingcode', 259, ['common_country_SouthSudan', '+211']),
    ('callingcode', 259, ['common_country_PitcairnIslands', '+64']),
    ('vehiclecode', 234, ['common_country_Germany', 'D']),
    ('vehiclecode', 234, ['common_country_Hungary', 'H']),
    ('vehiclecode', 234, ['common_country_Tanzania', 'EAT']),
    ('isocode', 265, ['common_country_Germany', 'DE', 'DEU', '276']),
    ('isocode', 265, ['common_country_RepublicoftheCongo', 'CG', 'COG', '178']),
    ('isocode', 265, ['common_country_SolomonIslands', 'SB', 'SLB', '090']),
    ('isocode', 265, ['common_country_Hawaii', 'US-HI', '', '']),
    ('ioccode', 205, ['common_country_Germany', 'GER']),
    ('embassycodes_ger', 164, ['common_country_Sweden', '119']),
    ('embassycodes_ger', 164, ['common_country_Singapore', '123']),
  ]) {
    test('$member: $sample', () async {
      final list = await rows(member);
      expect(list, hasLength(count));
      expect(list, anyElement(equals(sample)));
    });
  }

  test('Codes haben die richtige Form', () {
    for (final c in countries) {
      expect(c.callingCode, matches(r'^(\+\d+( \d+)?)?$'), reason: c.nameKey);
      expect(c.vehicleCode, matches(r'^[A-Z]*$'), reason: c.nameKey);
      expect(c.alpha3, matches(r'^([A-Z]{3})?$'), reason: c.nameKey);
      expect(c.numeric, matches(r'^(\d{3})?$'), reason: c.nameKey);
      expect(c.iocCode, matches(r'^([A-Z]{3})?$'), reason: c.nameKey);
      expect(c.alpha3.isEmpty, c.numeric.isEmpty, reason: c.nameKey);
    }
  });

  test('Eindeutige Codes stehen nur einmal da', () {
    for (final code in <String Function(Country)>[
      (c) => c.nameKey,
      (c) => c.alpha3,
      (c) => c.numeric,
      (c) => c.iocCode,
      (c) => c.embassyCode,
    ]) {
      final codes = countries.map(code).where((x) => x.isNotEmpty).toList();
      expect(codes.toSet(), hasLength(codes.length));
    }
  });
}
