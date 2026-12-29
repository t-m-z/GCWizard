import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/uic_wagoncode/logic/uic_wagoncode.dart';
import 'package:gc_wizard/tools/science_and_technology/uic_wagoncode/logic/uic_wagoncode_passenger_lettercodes.dart';

String _name(Object value) => value.toString().split('.').last;

UICWagonCodePassengerWagon _coach({String interoperability = '51', String category = '20', String heating = '00'}) =>
    UICWagonCode.fromNumber('${interoperability}80$category${heating}1234') as UICWagonCodePassengerWagon;

void main() {
  final texts = {
    for (var language in ['de', 'en'])
      language: jsonDecode(File('lib/application/i18n/assets/$language.json').readAsStringSync()) as Map<String, Object?>
  };

  void expectText(String key) {
    for (var language in texts.keys) {
      expect(texts[language], contains(key));
    }
  }

  group("UICWagonCode.passenger:", () {
    test('every number can be decoded', () {
      for (var i = 0; i < 10000; i++) {
        var digits = i.toString().padLeft(4, '0');
        var coach = _coach(category: digits.substring(0, 2), heating: digits.substring(2));
        if (coach.category.special != null) {
          expectText('uic_passenger_specialcategory_' + coach.category.number);
        }
      }
    });

    for (var (category, type, clazz, compartments) in const [
      ('04', 'INVALID', 'UNDEFINED', 'UNDEFINED'),
      ('06', 'SLEEPING', 'UNDEFINED', 'UNDEFINED'),
      ('12', 'INVALID', 'UNDEFINED', 'UNDEFINED'),
      ('14', 'SEATS', 'FIRST', 'UNDEFINED'),
      ('20', 'SEATS', 'SECOND', 'EQUAL_10'),
      ('23', 'SEATS', 'SECOND', 'UNDEFINED'),
      ('49', 'COUCHETTE', 'FIRST', 'LESS_EQUAL_9'),
      ('52', 'COUCHETTE', 'SECOND', 'GREATER_EQUAL_12'),
      ('55', 'INVALID', 'UNDEFINED', 'UNDEFINED'),
      ('73', 'SLEEPING', 'SECOND', 'LESS_10'),
      ('74', 'SLEEPING', 'FIRST', 'LESS_10'),
      ('76', 'SLEEPING', 'UNDEFINED', 'LESS_10'),
      ('88', 'SPECIAL', 'UNDEFINED', 'UNDEFINED'),
    ]) {
      test('category: $category', () {
        var actual = _coach(category: category).category;
        expect([_name(actual.type), _name(actual.clazz), _name(actual.compartments)], [type, clazz, compartments]);
      });
    }

    for (var (code, type, gaugeChange, pressurized) in const [
      ('58', 'NORMAL', 'BOGIE_CHANGE', false),
      ('59', 'NORMAL', 'AXLE_ADJUSTMENT', false),
      ('65', 'CAR_TRANSPORT', 'UNDEFINED', false),
      ('68', 'NORMAL', 'BOGIE_CHANGE', false),
      ('69', 'NORMAL', 'AXLE_ADJUSTMENT', false),
      ('70', 'NORMAL', 'UNDEFINED', true),
      ('71', 'INVALID', 'UNDEFINED', false),
      ('73', 'NORMAL', 'UNDEFINED', true),
    ]) {
      test('interoperability: $code', () {
        var actual = _coach(interoperability: code);
        expect([_name(actual.passengerWagonType), _name(actual.gaugeChangeMode), actual.pressurized], [type, gaugeChange, pressurized]);
      });
    }

    const steam = 'uic_passenger_heatingsystem_steam';
    for (var (code, values) in const [
      ('02', ['3000 V ~', '3000 V =']),
      ('17', ['1500 V ~', '1500 V =', steam]),
      ('20', [steam]),
      ('24', ['3000 V ~', '3000 V =', steam]),
      ('32', ['1000 V ~', '3000 V =']),
      ('36', ['1000 V ~', '1500 V ~', '1500 V =']),
      ('82', ['3000 V ~', '3000 V =']),
      ('85', ['1000 V ~', steam]),
    ]) {
      test('heating: $code', () {
        var actual = _coach(heating: code).heatingSystems!;
        expect(actual.map((e) => e.value), values);
        expect(actual.where((e) => e.value == steam).every((e) => e.onlyDomestic), true);
      });
    }

    test('heating: steam only in domestic traffic', () {
      for (var i = 0; i < 100; i++) {
        for (var system in _coach(heating: i.toString().padLeft(2, '0')).heatingSystems ?? const []) {
          if ((system.value as String).startsWith('uic_')) expectText(system.value as String);
          if (system.value == steam) expect(system.onlyDomestic, true, reason: '$i');
        }
      }
    });

    test('letters have texts', () {
      for (var letters in ['A', 'WLA', 'WLB', 'WLAB']) {
        uicPassengerWagonLetterCodes('80', letters).values.forEach(expectText);
      }
    });
  });

  group("UICWagonCode.freight:", () {
    test('classification codes only contain letters', () {
      for (var category in UICWagonCodesFreightClassificationCodes.values) {
        for (var codes in category.values) {
          for (var letters in codes.values) {
            expect(letters, matches(RegExp(r'^[a-z]*$')));
          }
        }
      }
    });

    test('descriptions belong to their letters', () {
      for (var category in UICWagonCodesFreightClassificationCodes.entries) {
        for (var codes in category.value.entries) {
          for (var second in codes.value.keys) {
            var wagon = UICWagonCode.fromNumber('2180${category.key}$second${codes.key}1234') as UICWagonCodeFreightWagon;
            wagon.classification.descriptions.forEach((letter, text) {
              expect(text, matches(RegExp('^uic_freight_codes_([0-9]{2}_)?${letter}_')));
              expectText(text);
            });
          }
        }
      }
    });

    test('types have texts', () {
      for (var i = 0; i < 50; i++) {
        var wagon = UICWagonCode.fromNumber('${i.toString().padLeft(2, '0')}8022751234');
        if (wagon is UICWagonCodeFreightWagon) {
          expectText('uic_freight_freighttype_' + _name(wagon.freightWagonType).toLowerCase());
        }
      }
    });

    test('numbers for letters', () {
      expect(uicFreightClassificationNumbers('billns', categoryLetter: 'H'), isNotEmpty);
      expect(uicFreightClassificationNumbers('affikk'), isNotEmpty);
      expect(uicFreightClassificationNumbers(''), isEmpty);
      for (var letter in ['K', 'O', 'R', 'L', 'S']) {
        var numbers = uicFreightClassificationNumbers('s', categoryLetter: letter);
        for (var number in numbers) {
          expect((UICWagonCode.fromNumber('2180${number}1234') as UICWagonCodeFreightWagon).category.letterCode, letter);
        }
      }
    });
  });

  test('UICWagonCode.special: subtypes have texts', () {
    for (var i = 0; i < 100; i++) {
      var vehicle = UICWagonCode.fromNumber('998091${i.toString().padLeft(2, '0')}1234') as UICWagonCodeSpecialVehicle;
      if (vehicle.subType != null) expectText(vehicle.subType!);
    }
  });

  test('UICCountryCodes', () {
    for (var (code, letters) in const [('21', 'BY'), ('40', 'CU'), ('58', 'AM'), ('62', 'MNE'), ('72', 'SRB')]) {
      expect(UICCountryCodes.firstWhere((e) => e.numberCode == code).letterCode, letters);
    }
  });
}
