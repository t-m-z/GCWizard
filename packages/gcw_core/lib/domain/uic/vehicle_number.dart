/// Die zwölfstellige UIC-Nummer eines Schienenfahrzeugs entschlüsseln (ARC-027).
///
/// Nach Anhang 6 der Entscheidung 2007/756/EG und der ETV Kennzeichnung der OTIF.
library;

import '../../src/output.dart';
import '../check_digits/members.dart';
import 'countries.dart';
import 'freight.dart';
import 'freight_index_letters.dart';
import 'heating.dart';

/// Merkmal, zugehörige Ziffern und Bedeutung; Merkmal und Bedeutung sind
/// Textschlüssel, wo es einen gibt.
typedef VehicleProperty = List<String>;

/// Die Merkmale als Tabelle: ohne eigene Bedeutung stehen dort die Ziffern, bei
/// Kennbuchstaben steht der Buchstabe vorn.
TableOutput propertyTable(List<VehicleProperty> properties) => TableOutput(
  const ['uic.property', 'uic.meaning'],
  [
    for (final [key, digits, meaning] in properties)
      [
        key == 'uic.index_letter' ? digits : key,
        meaning.isEmpty ? digits : meaning,
      ],
  ],
  translatedColumns: const {0, 1},
  sortTranslated: false,
);

/// Alle Merkmale des Fahrzeugs mit der Nummer [number] (12 Ziffern).
List<VehicleProperty> vehicleProperties(String number) {
  final kind = switch ((number.substring(0, 2), number[0])) {
    ('00', _) => 'outoforder',
    ('99', _) when number[4] == '9' => 'specialvehicle',
    (_, '9') => 'tractiveunit',
    (_, '5' || '6' || '7') => 'passengercoach',
    _ => 'freightwagon',
  };
  final right = checkDigitNumbers['uic']!.complete(number)[11];
  return [
    [
      'uic.vehicletype',
      kind == 'outoforder' || kind == 'specialvehicle'
          ? number.substring(0, 2)
          : number[0],
      'uic.vehicletype_$kind',
    ],
    [
      'uic.country',
      number.substring(2, 4),
      uicCountryName(number.substring(2, 4)),
    ],
    ...switch (kind) {
      'specialvehicle' => _specialVehicle(number),
      'tractiveunit' => _tractiveUnit(number),
      'passengercoach' => _passengerCoach(number),
      'freightwagon' => _freightWagon(number),
      _ => const [],
    },
    ['uic.runningnumber', number.substring(8, 11), ''],
    [
      'uic.checkdigit',
      number[11],
      number[11] == right ? 'uic.valid' : 'uic.invalid',
    ],
    if (number[11] != right) ['uic.right_checkdigit', right, ''],
  ];
}

String _yesNo(bool value) => value ? 'uic.yes' : 'uic.no';

List<VehicleProperty> _tractiveUnit(String number) {
  final type = number.substring(0, 2), country = number.substring(2, 4);
  final national = country == '80' || country == '85' ? '${country}_' : '';
  final steam = type == '90' && country == '80'
      ? int.parse(number.substring(5, 8))
      : null;
  final steamClass = switch (steam) {
    null || 0 => null,
    <= 19 => '001_019',
    <= 39 => '020_039',
    <= 59 => '040_059',
    <= 79 => '060_079',
    <= 96 => '080_096',
    97 || 98 => '097_098',
    99 => '099',
    _ => null,
  };
  return [
    ['uic.type', type, 'uic.tractiveunit_typecode_$national$type'],
    ['uic.tractiveunit_class', number.substring(4, 8), ''],
    if (steamClass != null)
      [
        'uic.category',
        number.substring(5, 8),
        'uic.tractiveunit_class_80_steam_$steamClass',
      ],
    if (steam != null)
      [
        'uic.tractiveunit_steam_oilburned',
        '',
        _yesNo(const {12, 42, 43, 59}.contains(steam)),
      ],
  ];
}

List<VehicleProperty> _specialVehicle(String number) {
  final running = number[5], type = number[6], subtype = number.substring(6, 8);
  final selfDriving = const {'1', '2', '4', '6', '8', '9'}.contains(running);
  final roadRail = const {'8', '9', '0'}.contains(running);
  const unassigned = {
    '09',
    '17',
    '18',
    '48',
    '49',
    '67',
    '68',
    '69',
    '78',
    '79',
    '88',
    '89',
    '97',
    '98',
    '99',
  };
  return [
    ['uic.type', type, 'uic.specialvehicle_type_$type'],
    [
      'uic.specialvehicle_subtype',
      number[7],
      unassigned.contains(subtype)
          ? 'uic.reserved'
          : subtype.endsWith('0')
          ? 'uic.other'
          : 'uic.specialvehicle_subtype_$subtype',
    ],
    [
      'uic.specialvehicle_putableintotrains',
      running,
      'uic.specialvehicle_putableintotrains_${switch (running) {
        '0' => 'special_restrictions',
        '1' || '2' || '3' => 'yes_more_equal_100',
        '4' || '5' => 'yes_less_100',
        '8' => 'yes_special_restrictions',
        '9' => 'no_special_restrictions',
        _ => 'no',
      }}',
    ],
    ['uic.specialvehicle_selfdriving', running, _yesNo(selfDriving)],
    if (selfDriving)
      [
        'uic.specialvehicle_maxspeedselfdrive',
        running,
        'uic.specialvehicle_maxspeedselfdrive_${running == '1' ? 'more_equal_100' : 'less_100'}',
      ],
    ['uic.specialvehicle_roadrail', running, _yesNo(roadRail)],
    if (type == '0' && '123456'.contains(number[7]))
      [
        'uic.specialvehicle_roadrail_drive',
        number[7],
        'uic.specialvehicle_roadrail_drive_cat${(int.parse(number[7]) + 1) ~/ 2}',
      ],
  ];
}

List<VehicleProperty> _freightWagon(String number) {
  final interchange = number.substring(0, 2),
      first = number[0],
      second = number[1];
  final international = '0123'.contains(first);
  final type = switch (second) {
    '0' => international ? 'invalid' : 'maintenance',
    '9' => international ? 'normal_ppw' : 'not_in_eu_registered',
    _ when !international => 'misc',
    '1' || '2' when '01'.contains(first) => 'normal_ten_interfrigo',
    _ => '01'.contains(first) ? 'fridge_legacy' : 'normal_ten_riv',
  };
  final gauge = switch (second) {
    '0' => international ? 'invalid' : 'both_possible',
    '9' =>
      !international
          ? 'both_possible'
          : '01'.contains(first)
          ? 'variable'
          : 'fixed',
    '2' || '4' || '6' || '8' => 'variable',
    _ => 'fixed',
  };
  final digits = number.substring(4, 8);
  return [
    ['uic.freight_freighttype', interchange, 'uic.freight_freighttype_$type'],
    ['uic.gaugetype', interchange, 'uic.freight_gaugetype_$gauge'],
    [
      'uic.freight_axletype',
      first,
      'uic.freight_axletype_${'024'.contains(first) ? 'single' : 'bogie'}',
    ],
    ...freightProperties(digits, number.substring(2, 4)),
  ];
}

/// Gattung, Bauart und Kennbuchstaben zum Ziffernblock [digits].
List<VehicleProperty> freightProperties(String digits, [String? country]) {
  final category = freightCategory(digits);
  final letters = freightIndexLetters[digits];
  return [
    [
      'uic.category',
      category,
      'uic.freight_category_${category.toLowerCase()}',
    ],
    [
      'uic.classification',
      digits,
      letters == null ? 'uic.reserved' : '$category$letters',
    ],
    for (final (group, meaning) in freightLetterMeanings(
      category,
      letters ?? '',
      country,
    ))
      ['uic.index_letter', group, meaning],
  ];
}

/// Austauschverfahren der Reisezugwagen (Ziffern 1 und 2): Art, Spurweite und
/// Klimaanlage. Fehlt der Code, ist er nicht vergeben.
const _passengerInterchange =
    <String, (String type, String? gauge, bool? airConditioned)>{
      '50': ('normal', 'fixed', null),
      '51': ('normal_or_car_transport', 'fixed', false),
      '52': ('normal', 'variable_1435_1520', false),
      '54': ('normal', 'variable_1435_1668', false),
      '55': ('historic', null, null),
      '56': ('normal', 'fixed', null),
      '57': ('normal', 'fixed', null),
      '58': ('normal', 'variable_1435_1520', null),
      '59': ('normal', 'variable_1435_1520', null),
      '60': ('maintenance', 'fixed', null),
      '61': ('normal', 'fixed', true),
      '62': ('normal', 'variable_1435_1520', true),
      '63': ('maintenance', null, null),
      '64': ('normal', 'variable_1435_1668', true),
      '65': ('car_transport', null, null),
      '66': ('normal', 'variable', null),
      '67': ('normal', 'fixed', null),
      '68': ('normal', 'variable_1435_1520', null),
      '69': ('normal', 'variable_1435_1520', null),
      '70': ('normal', 'fixed', true),
      '73': ('normal', 'fixed', true),
      '75': ('misc', null, null),
    };

/// Abteile je Gattung (Ziffern 5 und 6).
const _compartments = <String, String>{
  '10': '10',
  '11': 'uic.at_least_11',
  '16': 'uic.double_deck',
  '17': 'uic.at_most_7',
  '18': '8',
  '19': '9',
  '20': '10',
  '21': '11',
  '22': 'uic.at_least_12',
  '25': 'uic.double_deck_osjd',
  '26': 'uic.double_deck',
  '28': 'uic.at_most_8',
  '29': '9',
  '30': '10',
  '31': '11',
  '32': 'uic.at_least_12',
  '36': 'uic.double_deck',
  '38': 'uic.at_most_8',
  '39': '9',
  '40': '10',
  '44': 'uic.at_most_9',
  '49': 'uic.at_most_9',
  '50': '10',
  '51': '11',
  '52': 'uic.at_least_12',
  '59': 'uic.at_most_9',
  '70': '10',
  '71': '11',
  '72': '12',
  '73': 'uic.less_than_10',
  '74': 'uic.less_than_10',
  '75': 'uic.more_than_12',
  '76': 'uic.less_than_10',
};

const _axles = <String, String>{
  '14': 'two_or_three',
  '23': 'three',
  '24': 'two',
  '34': 'two_or_three',
  '93': 'two_or_three',
  '95': 'two_or_three',
  '97': 'two_or_three',
};

const _specialCategories = {
  '00',
  '06',
  '07',
  '08',
  '09',
  '80',
  '81',
  '82',
  '84',
  '85',
  '86',
  '87',
  '88',
  '89', //
  '90', '91', '92', '93', '94', '95', '96', '97', '98', '99',
};

List<VehicleProperty> _passengerCoach(String number) {
  final code = number.substring(0, 2);
  final interchange = _passengerInterchange[code];
  return [
    if (interchange case (final type, final gauge, final airConditioned)) ...[
      [
        'uic.passenger_passengertype',
        code,
        'uic.passenger_passengertype_$type',
      ],
      [
        'uic.passenger_internationalusage',
        code,
        'uic.passenger_internationalusage_${switch (code[1]) {
          '0' => 'only_domestic',
          '5' => 'international_with_specialpermission',
          '6' => 'only_ten',
          '7' || '8' || '9' => 'only_ppw',
          _ => 'ten_and_ppw',
        }}',
      ],
      if (gauge != null)
        ['uic.gaugetype', code, 'uic.passenger_gaugetype_$gauge'],
      if (code[1] == '8' || code[1] == '9')
        [
          'uic.passenger_gaugechangemode',
          code,
          'uic.passenger_gaugechangemode_${code[1] == '8' ? 'bogie_change' : 'axle_adjustment'}',
        ],
      if (airConditioned != null)
        ['uic.passenger_airconditioned', code, _yesNo(airConditioned)],
      if (code[0] == '7' && airConditioned == true)
        ['uic.passenger_pressurized', code, 'uic.yes'],
    ] else
      ['uic.interoperability', code, 'uic.reserved'],
    ..._passengerCategory(number.substring(4, 6)),
    [
      'uic.passenger_maxspeed',
      number[6],
      'uic.passenger_maxspeed_${switch (number[6]) {
        '0' || '1' || '2' => 'to_120',
        '3' || '4' || '5' || '6' => 'to_140',
        '7' || '8' => 'to_160',
        _ => 'greater_160',
      }}',
    ],
    if (!heatingSystems.containsKey(number.substring(6, 8)))
      ['uic.passenger_heatingsystem', number.substring(6, 8), 'uic.reserved'],
  ];
}

List<VehicleProperty> _passengerCategory(String code) {
  final special = _specialCategories.contains(code);
  final compartments = _compartments[code];
  final axles = _axles[code];
  final type = switch (code) {
    '01' || '02' || '03' => 'seats',
    '05' => 'couchette',
    '06' || '07' => 'sleeping',
    _ when special => 'special',
    _ when compartments == null && axles == null => null,
    _ => switch (code[0]) {
      '4' || '5' => 'couchette',
      '7' => 'sleeping',
      _ => 'seats',
    },
  };
  if (type == null) {
    return [
      ['uic.category', code, 'uic.reserved'],
    ];
  }
  final travelClass = switch (code) {
    '01' || '49' || '74' => 'first',
    '02' || '73' => 'second',
    '03' || '40' || '44' => 'first_second',
    _ => switch (code[0]) {
      '1' => 'first',
      '2' || '5' => 'second',
      '3' => 'first_second',
      _ => null,
    },
  };
  return [
    ['uic.category', code, 'uic.passenger_category_type_$type'],
    if (special)
      [
        'uic.passenger_specialcategory',
        code,
        'uic.passenger_specialcategory_$code',
      ],
    if (travelClass != null)
      [
        'uic.passenger_category_class',
        code,
        'uic.passenger_category_class_$travelClass',
      ],
    if (compartments != null)
      ['uic.passenger_category_compartements', code, compartments],
    if (axles != null)
      ['uic.passenger_axles', code, 'uic.passenger_axles_$axles'],
    if (code[0] == '0' && code != '00')
      ['uic.passenger_private', code, 'uic.yes'],
  ];
}
