// Eisenbahn-Wagennummern (UIC). Mit der alten App verglichen; was hier anders
// ist, folgt Anhang 6 der Europäischen Eisenbahnagentur und der ETV
// Kennzeichnung der OTIF.
import 'package:gcw_core/domain/uic/countries.dart';
import 'package:gcw_core/domain/uic/freight.dart';
import 'package:gcw_core/domain/uic/heating.dart';
import 'package:gcw_core/domain/uic/passenger_letters.dart';
import 'package:gcw_core/domain/uic/vehicle_number.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Bedeutung je Merkmal, ohne `uic.` davor.
Map<String, String> properties(String number) => {
  for (final [key, _, meaning] in vehicleProperties(number))
    key.replaceFirst('uic.', ''): meaning.replaceFirst('uic.', ''),
};

void main() {
  group('Wagennummer', () {
    test('Lokomotive', () async {
      final output = await runOk('uic_wagoncode', {
        'number': '91 80 6193 296-1',
      }) as SectionsOutput;
      expect((output.sections.single.output as TableOutput).rows, [
        ['uic.vehicletype', 'uic.vehicletype_tractiveunit'],
        ['uic.country', 'common_country_Germany'],
        ['uic.type', 'uic.tractiveunit_typecode_80_91'],
        ['uic.tractiveunit_class', '6193'],
        ['uic.runningnumber', '296'],
        ['uic.checkdigit', 'uic.valid'],
      ]);
    });

    test('Dampflokomotive', () {
      final found = properties('908000423470');
      expect(found['category'], 'tractiveunit_class_80_steam_040_059');
      expect(found['tractiveunit_steam_oilburned'], 'yes');
    });

    test('Güterwagen mit falscher Prüfziffer', () {
      final rows = vehicleProperties('218122752345');
      expect(rows, contains(equals(['uic.checkdigit', '5', 'uic.invalid'])));
      expect(rows, contains(equals(['uic.classification', '2275', 'Hbills'])));
      expect(
        rows,
        contains(equals(['uic.index_letter', 'll', 'uic.freight_codes_ll_2'])),
      );
      final right = rows.singleWhere((row) => row[0] == 'uic.right_checkdigit');
      expect(
        properties('21812275234${right[1]}'),
        containsPair('checkdigit', 'valid'),
      );
    });

    test('Spezialfahrzeug und außer Dienst', () {
      final special = properties('998090011234');
      expect(special['vehicletype'], 'vehicletype_specialvehicle');
      expect(special['specialvehicle_roadrail'], 'yes');
      expect(
        special['specialvehicle_roadrail_drive'],
        'specialvehicle_roadrail_drive_cat1',
      );
      expect(properties('998091781234')['specialvehicle_subtype'], 'reserved');
      expect(
        properties('008012345678')['vehicletype'],
        'vehicletype_outoforder',
      );
    });

    test('Reisezugwagen: Austauschverfahren', () {
      expect(
        properties('658010001234')['passenger_passengertype'],
        'passenger_passengertype_car_transport',
      );
      expect(
        properties('588010001234')['passenger_gaugechangemode'],
        'passenger_gaugechangemode_bogie_change',
      );
      expect(
        properties('698010001234')['passenger_gaugechangemode'],
        'passenger_gaugechangemode_axle_adjustment',
      );
      expect(properties('708010001234')['passenger_pressurized'], 'yes');
      expect(properties('738010001234')['passenger_pressurized'], 'yes');
      expect(properties('718010001234')['interoperability'], 'reserved');
    });

    test('Reisezugwagen: Gattung', () {
      // Die alte App stürzte bei 04 ab.
      expect(properties('518004001234')['category'], 'reserved');
      expect(properties('518012001234')['category'], 'reserved');
      final sleeping = properties('518074001234');
      expect(sleeping['category'], 'passenger_category_type_sleeping');
      expect(
        sleeping['passenger_category_class'],
        'passenger_category_class_first',
      );
      expect(sleeping['passenger_category_compartements'], 'less_than_10');
      expect(
        properties('518006001234')['passenger_specialcategory'],
        'passenger_specialcategory_06',
      );
    });

    test('Heizung als eigene Tabelle', () async {
      final output = await runOk('uic_wagoncode', {
        'number': '518020171234',
      }) as SectionsOutput;
      expect((output.sections.last.output as TableOutput).rows, [
        ['1500 V ~', ''],
        ['1500 V =', ''],
        ['uic.passenger_heatingsystem_steam', 'uic.heating_domestic'],
      ]);
      expect(properties('518020011234')['passenger_heatingsystem'], 'reserved');
      expect(heatingSystems['82'], [('3000 V ~', ''), ('3000 V =', '')]);
    });

    test('jeder Textschlüssel hat einen Text', () {
      final keys = <String>{};
      void collect(String number) {
        for (final [key, _, meaning] in vehicleProperties(number)) {
          keys.addAll([key, meaning]);
        }
      }

      String pad(int value, int length) => '$value'.padLeft(length, '0');
      for (var i = 0; i < 100; i++) {
        for (final country in ['50', '80', '85', '87']) {
          collect('${pad(i, 2)}${country}22750000');
          collect('51$country${pad(i, 2)}000000');
          collect('9080${pad(i, 4)}0000');
        }
        for (var j = 0; j < 10; j++) {
          collect('99809$j${pad(i, 2)}0000');
        }
      }
      for (var i = 0; i < 10000; i++) {
        for (final country in ['50', '80', '85', '87']) {
          collect('21$country${pad(i, 4)}0000');
        }
      }
      for (final values in heatingSystems.values) {
        for (final (value, note) in values) {
          keys.addAll([value, note]);
        }
      }
      expect(
        keys.where(
          (key) =>
              (key.startsWith('uic.') || key.startsWith('common_')) &&
              !englishTexts.containsKey(key),
        ),
        isEmpty,
      );
    });

    test('Fehler', () async {
      expect(
        (await runErr('uic_wagoncode', {'number': '91 80 6193 296'})).code,
        'error_uic_number',
      );
    });
  });

  group('Bauart von Güterwagen', () {
    const tool = 'uic_wagoncode_freight_classification';
    Future<String> code(String text) async =>
        ((await runOk(tool, {
                  'code': text,
                }) as SectionsOutput).sections.first.output
                as TextOutput)
            .value;

    test('Ziffern in Buchstaben', () async {
      expect(await code('2275'), 'Hbills');
      expect(await code('21 81 2275 234-5'), 'Hbills');
      expect(await code('6010'), 'F');
    });

    test('Buchstaben in Ziffern', () async {
      final numbers = (await code('Hbills')).split(', ');
      expect(numbers, contains('2275'));
      expect(numbers, everyElement(startsWith('2')));
      expect(await code('Hsllib'), await code('Hbills'));
      final all = await runOk(tool, {'code': 's'}) as TableOutput;
      expect({
        for (final row in all.rows) row[1][0],
      }, hasLength(greaterThan(3)));
    });

    test('Gattungen mit gleicher Ziffer bleiben getrennt', () {
      for (final MapEntry(key: category, value: digit)
          in freightCategories.entries) {
        final numbers = freightNumbers('${category}s');
        expect(numbers, everyElement(startsWith(digit)));
        expect(
          numbers.map(freightCategory).toSet(),
          anyOf(isEmpty, {category}),
        );
      }
    });

    test('Bedeutung: die genaueste gilt', () {
      expect(
        freightLetterMeanings('G', 'bs').first.$2,
        'uic.freight_codes_b_2',
      );
      expect(freightLetterMeanings('G', 'abs')[1].$2, 'uic.freight_codes_b_5');
      // Die alte App nannte hier die Zahl der Radsätze.
      expect(
        freightLetterMeanings('R', 'mm').single.$2,
        'uic.freight_codes_mm_2',
      );
      expect(
        freightLetterMeanings('H', 'ii').single.$2,
        'uic.freight_codes_ii_1',
      );
      expect(freightLetterMeanings('H', 't').single.$2, 'uic.national_letter');
      expect(
        freightLetterMeanings('H', 't', '80').single.$2,
        'uic.freight_codes_80_t_1',
      );
    });

    test('Fehler', () async {
      for (final (text, error) in [
        ('12', 'error_uic_freight'),
        ('Abc', 'error_uic_freight'),
        ('Hxyz', 'error_uic_freight_unknown'),
        ('918061932961', 'error_uic_not_freight'),
      ]) {
        expect((await runErr(tool, {'code': text})).code, error, reason: text);
      }
    });
  });

  test('Buchstaben der Reisezugwagen', () async {
    expect(passengerLetterMeanings('80', 'WLABmz').keys, ['WLAB', 'm', 'z']);
    expect(passengerLetterMeanings('80', 'Bnrz').keys, ['B', 'n', 'r', 'z']);
    expect(passengerLetterMeanings('50', 'DBv'), {
      'DB': 'uic.passenger_letters_category_80_db',
      'v': 'uic.passenger_letters_classification_dr_v',
    });
    expect(passengerLetterMeanings('81', 'Bmpz-l/s').keys, [
      'B', 'm', 'p', 'z', '-l', '/s', //
    ]);
    expect(
      passengerLetterMeanings('other', 'WLA').values.single,
      'uic.passenger_letters_category_wla',
    );
    final table = await runOk('uic_wagoncode_passenger_lettercodes', {
      'country': '80',
      'letters': 'WR',
    }) as TableOutput;
    expect(table.rows, [
      ['WR', 'uic.passenger_letters_category_wr'],
    ]);
    expect(
      (await runErr('uic_wagoncode_passenger_lettercodes', {
        'country': '80',
        'letters': '?',
      })).code,
      'error_uic_letters',
    );
  });

  test('Ländercodes', () async {
    expect({
      for (final c in uicCountries) c.number,
    }, hasLength(uicCountries.length));
    final table = await runOk('uic_wagoncode_countrycodes', {}) as TableOutput;
    expect(table.rows, contains(equals(['common_country_Germany', '80', 'D'])));
    expect(
      table.rows,
      contains(equals(['common_country_Serbia', '72', 'SRB'])),
    );
    for (final country in uicCountries) {
      expect(englishTexts, contains(country.nameKey));
    }
  });

  test('Fahrzeughalter', () async {
    Future<List<List<String>>> search(String text) async => (await runOk(
      'uic_wagoncode_vkm',
      {'search': text},
      assets: libAssets,
    ) as TableOutput).rows;
    // Zuerst die Kürzel, dann die Namen.
    expect((await search('aae')).first, ['AAE', 'AAE GmbH', 'DE']);
    expect(await search('zaklady azotowe'), isNotEmpty);
    expect(await search('Zakłady Azotowe'), await search('zaklady azotowe'));
    expect(
      (await runErr('uic_wagoncode_vkm', {
        'search': 'gibtesnicht',
      }, assets: libAssets)).code,
      'error_uic_keeper',
    );
  });
}
