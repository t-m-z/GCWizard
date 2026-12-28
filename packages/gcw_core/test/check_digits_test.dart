// Prüfziffern: Fälle aus der (berichtigten) alten App, dazu Einzelheiten,
// Fehlermeldungen und die Bankleitzahlen.
import 'package:gcw_core/domain/check_digits/check_digit_member.dart';
import 'package:gcw_core/domain/check_digits/details.dart';
import 'package:gcw_core/domain/check_digits/iban_data.dart';
import 'package:gcw_core/domain/check_digits/members.dart';
import 'package:gcw_core/domain/check_digits/members_data.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _check = 'checkdigits_checknumber';
const _digit = 'checkdigits_calculate_digit';
const _missing = 'checkdigits_calculate_number';

void main() {
  Future<Map<String, String?>> sections(String member, String number) async {
    final output = await runOk(_check, {
      'member': member,
      'number': number,
    }, assets: libAssets) as SectionsOutput;
    return {for (final s in output.sections) s.labelKey: s.output.copy};
  }

  test('jedes Mitglied hat einen Rechenweg', () {
    expect(checkDigitNumbers.keys, checkDigitMembers.map((m) => m.id));
  });

  group('prüfen', () {
    test('creditcard 36123456700002 ist richtig', () async {
      expect(
        (await sections('creditcard', '36123456700002'))['checkdigits.correct'],
        '36123456700002',
      );
    });
    test('creditcard 36133088888000 ist richtig', () async {
      expect(
        (await sections('creditcard', '36133088888000'))['checkdigits.correct'],
        '36133088888000',
      );
    });
    test('creditcard 30535335735253 ist richtig', () async {
      expect(
        (await sections('creditcard', '30535335735253'))['checkdigits.correct'],
        '30535335735253',
      );
    });
    test('creditcard 38520000023237 ist richtig', () async {
      expect(
        (await sections('creditcard', '38520000023237'))['checkdigits.correct'],
        '38520000023237',
      );
    });
    test('creditcard 30569309025904 ist richtig', () async {
      expect(
        (await sections('creditcard', '30569309025904'))['checkdigits.correct'],
        '30569309025904',
      );
    });
    test('creditcard 36000000000008 ist richtig', () async {
      expect(
        (await sections('creditcard', '36000000000008'))['checkdigits.correct'],
        '36000000000008',
      );
    });
    test('creditcard 2720997206529952 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '2720997206529952',
        ))['checkdigits.correct'],
        '2720997206529952',
      );
    });
    test('creditcard 5399000110008 ist richtig', () async {
      expect(
        (await sections('creditcard', '5399000110008'))['checkdigits.correct'],
        '5399000110008',
      );
    });
    test('creditcard 375987654321004 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '375987654321004',
        ))['checkdigits.correct'],
        '375987654321004',
      );
    });
    test('creditcard 373220167232001 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '373220167232001',
        ))['checkdigits.correct'],
        '373220167232001',
      );
    });
    test('creditcard 4227012345678902 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '4227012345678902',
        ))['checkdigits.correct'],
        '4227012345678902',
      );
    });
    test('creditcard 4000123456789017 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '4000123456789017',
        ))['checkdigits.correct'],
        '4000123456789017',
      );
    });
    test('creditcard 4538123456789018 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '4538123456789018',
        ))['checkdigits.correct'],
        '4538123456789018',
      );
    });
    test('creditcard 4000123456789017 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '4000123456789017',
        ))['checkdigits.correct'],
        '4000123456789017',
      );
    });
    test('creditcard 2205450000000006 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '2205450000000006',
        ))['checkdigits.correct'],
        '2205450000000006',
      );
    });
    test('creditcard 1778800000000001 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '1778800000000001',
        ))['checkdigits.correct'],
        '1778800000000001',
      );
    });
    test('creditcard 1788801234567896 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '1788801234567896',
        ))['checkdigits.correct'],
        '1788801234567896',
      );
    });
    test('creditcard 8576494376432235 ist richtig', () async {
      expect(
        (await sections(
          'creditcard',
          '8576494376432235',
        ))['checkdigits.correct'],
        '8576494376432235',
      );
    });
    test('creditcard 5399000110003 ist falsch', () async {
      final result = await sections('creditcard', '5399000110003');
      expect(result['checkdigits.if_check_digit_wrong'], '5399000110008');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '0399000110003',
          '5599000110003',
          '5349000110003',
          '5392000110003',
          '5399500110003',
          '5399070110003',
          '5399005110003',
          '5399000810003',
          '5399000160003',
          '5399000117003',
          '5399000110503',
          '5399000110073',
        ]),
      );
    });
    test('de_taxid 12345678903 ist richtig', () async {
      expect(
        (await sections('de_taxid', '12345678903'))['checkdigits.correct'],
        '12345678903',
      );
    });
    test('de_taxid 12345678901 ist falsch', () async {
      final result = await sections('de_taxid', '12345678901');
      expect(result['checkdigits.if_check_digit_wrong'], '12345678903');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '02345678901',
          '19345678901',
          '12745678901',
          '12325678901',
          '12342678901',
          '12345178901',
          '12345688901',
          '12345671901',
          '12345678501',
          '12345678911',
        ]),
      );
    });
    test('ean 1234567890128 ist richtig', () async {
      expect(
        (await sections('ean', '1234567890128'))['checkdigits.correct'],
        '1234567890128',
      );
    });
    test('ean 1234567890127 ist falsch', () async {
      final result = await sections('ean', '1234567890127');
      expect(result['checkdigits.if_check_digit_wrong'], '1234567890128');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '2234567890127',
          '1934567890127',
          '1244567890127',
          '1231567890127',
          '1234667890127',
          '1234537890127',
          '1234568890127',
          '1234567590127',
          '1234567800127',
          '1234567897127',
          '1234567890227',
          '1234567890197',
        ]),
      );
    });
    test('ean 96385074 ist richtig', () async {
      expect(
        (await sections('ean', '96385074'))['checkdigits.correct'],
        '96385074',
      );
    });
    test('ean 12345670 ist richtig', () async {
      expect(
        (await sections('ean', '12345670'))['checkdigits.correct'],
        '12345670',
      );
    });
    test('ean 4006381333931 ist richtig', () async {
      expect(
        (await sections('ean', '4006381333931'))['checkdigits.correct'],
        '4006381333931',
      );
    });
    test('ean 5901234123457 ist richtig', () async {
      expect(
        (await sections('ean', '5901234123457'))['checkdigits.correct'],
        '5901234123457',
      );
    });
    test('ean 4012345000092 ist richtig', () async {
      expect(
        (await sections('ean', '4012345000092'))['checkdigits.correct'],
        '4012345000092',
      );
    });
    test('ean 4006381333900 ist richtig', () async {
      expect(
        (await sections('ean', '4006381333900'))['checkdigits.correct'],
        '4006381333900',
      );
    });
    test('ean 12345678901231 ist richtig', () async {
      expect(
        (await sections('ean', '12345678901231'))['checkdigits.correct'],
        '12345678901231',
      );
    });
    test('ean 123456789012345675 ist richtig', () async {
      expect(
        (await sections('ean', '123456789012345675'))['checkdigits.correct'],
        '123456789012345675',
      );
    });
    test('ean 12345677 ist falsch', () async {
      final result = await sections('ean', '12345677');
      expect(result['checkdigits.if_check_digit_wrong'], '12345670');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '22345677',
          '15345677',
          '12445677',
          '12375677',
          '12346677',
          '12345977',
          '12345687',
        ]),
      );
    });
    test('euro NA3509770816 ist richtig', () async {
      expect(
        (await sections('euro', 'NA3509770816'))['checkdigits.correct'],
        'NA3509770816',
      );
    });
    test('euro N61137837714 ist richtig', () async {
      expect(
        (await sections('euro', 'N61137837714'))['checkdigits.correct'],
        'N61137837714',
      );
    });
    test('euro NA3509770815 ist falsch', () async {
      final result = await sections('euro', 'NA3509770815');
      expect(result['checkdigits.if_check_digit_wrong'], 'NA3509770816');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          'FA3509770815',
          'XA3509770815',
          'NB3509770815',
          'NK3509770815',
          'NT3509770815',
          'NA4509770815',
          'NA3609770815',
          'NA3519770815',
          'NA3501770815',
          'NA3509870815',
          'NA3509780815',
          'NA3509771815',
          'NA3509770015',
          'NA3509770915',
          'NA3509770825',
        ]),
      );
    });
    test('euro N61137837713 ist falsch', () async {
      final result = await sections('euro', 'N61137837713');
      expect(result['checkdigits.if_check_digit_wrong'], 'N61137837714');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          'F61137837713',
          'X61137837713',
          'NF1137837713',
          'NO1137837713',
          'NX1137837713',
          'N62137837713',
          'N61237837713',
          'N61147837713',
          'N61138837713',
          'N61137037713',
          'N61137937713',
          'N61137847713',
          'N61137838713',
          'N61137837813',
          'N61137837723',
        ]),
      );
    });
    test('iban GB29NWBK60161331926819 ist richtig', () async {
      expect(
        (await sections(
          'iban',
          'GB29NWBK60161331926819',
        ))['checkdigits.correct'],
        'GB29NWBK60161331926819',
      );
    });
    test('iban HR1210010051863000160 ist richtig', () async {
      expect(
        (await sections(
          'iban',
          'HR1210010051863000160',
        ))['checkdigits.correct'],
        'HR1210010051863000160',
      );
    });
    test('iban BE68539007547034 ist richtig', () async {
      expect(
        (await sections('iban', 'BE68539007547034'))['checkdigits.correct'],
        'BE68539007547034',
      );
    });
    test('iban NO9386011117947 ist richtig', () async {
      expect(
        (await sections('iban', 'NO9386011117947'))['checkdigits.correct'],
        'NO9386011117947',
      );
    });
    test('iban NO9386011117946 ist falsch', () async {
      final result = await sections('iban', 'NO9386011117946');
      expect(result['checkdigits.if_check_digit_wrong'], 'NO2386011117946');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>['NO9386611117946', 'NO9386011117947']),
      );
    });
    test('imei 352099001761481 ist richtig', () async {
      expect(
        (await sections('imei', '352099001761481'))['checkdigits.correct'],
        '352099001761481',
      );
    });
    test('imei 352099001761482 ist falsch', () async {
      final result = await sections('imei', '352099001761482');
      expect(result['checkdigits.if_check_digit_wrong'], '352099001761481');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '252099001761482',
          '302099001761482',
          '351099001761482',
          '352999001761482',
          '352089001761482',
          '352094001761482',
          '352099901761482',
          '352099091761482',
          '352099000761482',
          '352099001261482',
          '352099001751482',
          '352099001765482',
          '352099001761382',
          '352099001761432',
        ]),
      );
    });
    test('isbn 9783446469471 ist richtig', () async {
      expect(
        (await sections('isbn', '9783446469471'))['checkdigits.correct'],
        '9783446469471',
      );
    });
    test('isbn 3446193138 ist richtig', () async {
      expect(
        (await sections('isbn', '3446193138'))['checkdigits.correct'],
        '3446193138',
      );
    });
    test('isbn 0306406152 ist richtig', () async {
      expect(
        (await sections('isbn', '0306406152'))['checkdigits.correct'],
        '0306406152',
      );
    });
    test('isbn 080442957X ist richtig', () async {
      expect(
        (await sections('isbn', '080442957X'))['checkdigits.correct'],
        '080442957X',
      );
    });
    test('isbn 3446193137 ist falsch', () async {
      final result = await sections('isbn', '3446193137');
      expect(result['checkdigits.if_check_digit_wrong'], '3446193138');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '2446193137',
          '3946193137',
          '3406193137',
          '3443193137',
          '3446393137',
          '3446173137',
          '3446196137',
          '3446193537',
          '3446193197',
        ]),
      );
    });
    test('isbn 9783446469470 ist falsch', () async {
      final result = await sections('isbn', '9783446469470');
      expect(result['checkdigits.if_check_digit_wrong'], '9783446469471');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '0783446469470',
          '9483446469470',
          '9793446469470',
          '9780446469470',
          '9783546469470',
          '9783416469470',
          '9783447469470',
          '9783446169470',
          '9783446479470',
          '9783446466470',
          '9783446469570',
          '9783446469440',
        ]),
      );
    });
    test('isbn 9783446469472 ist falsch', () async {
      final result = await sections('isbn', '9783446469472');
      expect(result['checkdigits.if_check_digit_wrong'], '9783446469471');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '8783446469472',
          '9083446469472',
          '9773446469472',
          '9786446469472',
          '9783346469472',
          '9783476469472',
          '9783445469472',
          '9783446769472',
          '9783446459472',
          '9783446462472',
          '9783446469372',
          '9783446469402',
        ]),
      );
    });
    test('uic 91806193296 hat die falsche Länge', () async {
      final error = await runErr(_check, {
        'member': 'uic',
        'number': '91806193296',
      });
      expect(error.code, 'error_checkdigits_length');
    });
    test('uic 9180619329610 hat die falsche Länge', () async {
      final error = await runErr(_check, {
        'member': 'uic',
        'number': '9180619329610',
      });
      expect(error.code, 'error_checkdigits_length');
    });
    test('uic 918061932961 ist richtig', () async {
      expect(
        (await sections('uic', '918061932961'))['checkdigits.correct'],
        '918061932961',
      );
    });
    test('uic 218099039149 ist richtig', () async {
      expect(
        (await sections('uic', '218099039149'))['checkdigits.correct'],
        '218099039149',
      );
    });
    test('uic 318166502860 ist richtig', () async {
      expect(
        (await sections('uic', '318166502860'))['checkdigits.correct'],
        '318166502860',
      );
    });
    test('uic 123456789012 ist falsch', () async {
      final result = await sections('uic', '123456789012');
      expect(result['checkdigits.if_check_digit_wrong'], '123456789015');
      expect(
        (result['checkdigits.if_other_wrong'] ?? '').split('\n'),
        containsAll(<String>[
          '723456789012',
          '153456789012',
          '129456789012',
          '123756789012',
          '123426789012',
          '123459789012',
          '123456489012',
          '123456719012',
          '123456781012',
          '123456789312',
          '123456789072',
        ]),
      );
    });
  });

  for (final (member, number, expected) in const [
    ('creditcard', '539900011000', '5399000110008'),
    ('de_taxid', '1234567890', '12345678903'),
    ('ean', '123456789012', '1234567890128'),
    ('ean', '1234567', '12345670'),
    ('ean', '9638507', '96385074'),
    ('ean', '1234567890123', '12345678901231'),
    ('ean', '12345678901234567', '123456789012345675'),
    ('euro', 'NA350977081', 'NA3509770816'),
    ('euro', 'N6113783771', 'N61137837714'),
    ('iban', 'NO86011117947', 'NO9386011117947'),
    ('iban', 'PKSCBL0000001123456702', 'PK36SCBL0000001123456702'),
    ('imei', '35209900176148', '352099001761481'),
    ('isbn', '978344646947', '9783446469471'),
    ('isbn', '344619313', '3446193138'),
    ('isbn', '080442957', '080442957X'),
    ('uic', '12345678901', '123456789015'),
  ]) {
    test('Prüfziffer $member $number', () async {
      final output = await runOk(_digit, {'member': member, 'number': number});
      expect(output.copy, expected);
    });
  }

  for (final (member, pattern, expected) in const [
    (
      'creditcard',
      '?39900011000?',
      [
        '0399000110003',
        '1399000110002',
        '2399000110001',
        '3399000110000',
        '4399000110009',
        '5399000110008',
        '6399000110007',
        '7399000110006',
        '8399000110005',
        '9399000110004',
      ],
    ),
    ('creditcard', '431199735?721514', ['4311997359721514']),
    ('creditcard', '601123594579?532', ['6011235945798532']),
    ('creditcard', '44597?5226343159', ['4459735226343159']),
    ('creditcard', '52019905?5347521', ['5201990565347521']),
    ('creditcard', '42462?3983142695', ['4246273983142695']),
    ('creditcard', '51?0524573746364', ['5110524573746364']),
    (
      'de_taxid',
      '12?4567890?',
      [
        '12045678909',
        '12145678904',
        '12245678900',
        '12345678903',
        '12445678907',
        '12545678906',
        '12645678905',
        '12745678901',
        '12845678902',
        '12945678908',
      ],
    ),
    ('ean', '1234567?', ['12345670']),
    (
      'ean',
      '?234567?',
      [
        '02345673',
        '12345670',
        '22345677',
        '32345674',
        '42345671',
        '52345678',
        '62345675',
        '72345672',
        '82345679',
        '92345676',
      ],
    ),
    (
      'euro',
      'N?350977081?',
      [
        'N03509770818',
        'N13509770817',
        'N23509770816',
        'N33509770815',
        'N43509770814',
        'N53509770813',
        'N63509770812',
        'N73509770811',
        'N83509770819',
        'N93509770818',
        'NA3509770816',
        'NB3509770815',
        'NC3509770814',
        'ND3509770813',
        'NE3509770812',
        'NF3509770811',
        'NG3509770819',
        'NH3509770818',
        'NI3509770817',
        'NJ3509770816',
        'NK3509770815',
        'NL3509770814',
        'NM3509770813',
        'NN3509770812',
        'NO3509770811',
        'NP3509770819',
        'NQ3509770818',
        'NR3509770817',
        'NS3509770816',
        'NT3509770815',
        'NU3509770814',
        'NV3509770813',
        'NW3509770812',
        'NX3509770811',
        'NY3509770819',
        'NZ3509770818',
      ],
    ),
    ('euro', 'N6113?837714', ['N61137837714']),
    ('iban', 'NO?38601111794?', ['NO2386011117946', 'NO9386011117947']),
    (
      'iban',
      'PK36S?BL000000112345670?',
      [
        'PK36SBBL000000112345670G',
        'PK36SCBL0000001123456702',
        'PK36SDBL000000112345670B',
        'PK36SGBL0000001123456701',
        'PK36SKBL0000001123456700',
        'PK36SOBL000000112345670W',
        'PK36SQBL000000112345670R',
        'PK36SSBL000000112345670M',
        'PK36SUBL000000112345670H',
        'PK36SWBL000000112345670C',
      ],
    ),
    (
      'imei',
      '35?09900176148?',
      [
        '350099001761483',
        '351099001761482',
        '352099001761481',
        '353099001761480',
        '354099001761489',
        '355099001761488',
        '356099001761487',
        '357099001761486',
        '358099001761485',
        '359099001761484',
      ],
    ),
    (
      'isbn',
      '978?44646947?',
      [
        '9780446469470',
        '9781446469477',
        '9782446469474',
        '9783446469471',
        '9784446469478',
        '9785446469475',
        '9786446469472',
        '9787446469479',
        '9788446469476',
        '9789446469473',
      ],
    ),
    ('isbn', '344619313?', ['3446193138']),
    (
      'isbn',
      '08?442957?',
      [
        '080442957X',
        '0814429572',
        '0824429575',
        '0834429578',
        '0844429570',
        '0854429573',
        '0864429576',
        '0874429579',
        '0884429571',
        '0894429574',
      ],
    ),
    ('isbn', '?80442957X', ['080442957X']),
    (
      'uic',
      '1?345678?901',
      [
        '103456784901',
        '113456788901',
        '123456783901',
        '133456787901',
        '143456782901',
        '153456786901',
        '163456781901',
        '173456785901',
        '183456780901',
        '193456789901',
      ],
    ),
  ]) {
    test('fehlende Stellen $member $pattern', () async {
      final output = await runOk(_missing, {
        'member': member,
        'number': pattern,
      }, assets: libAssets);
      expect(output.copy!.split('\n'), expected);
    });
  }

  test('Leerzeichen, Bindestriche und Kleinbuchstaben sind erlaubt', () async {
    expect(
      await sections('iban', 'gb29 nwbk 6016 1331 9268 19'),
      containsPair('checkdigits.correct', 'GB29NWBK60161331926819'),
    );
    expect(
      await sections('isbn', '978-3-446-46947-1'),
      containsPair('checkdigits.correct', '9783446469471'),
    );
  });

  test('Anzeige in Gruppen, Kopie ohne', () async {
    final iban = await runOk(_digit, {
      'member': 'iban',
      'number': 'NO86011117947',
    });
    expect(
      (iban.copy, iban.display),
      ('NO9386011117947', 'NO93 8601 1117 947'),
    );
    final uic = await runOk(_digit, {'member': 'uic', 'number': '21812471217'});
    expect(uic.display, '21 81 2471 217-${uic.copy![11]}');
  });

  test('ISBN: Verlag und Titel vollständig, Gruppe je nach Präfix', () async {
    expect(await sections('isbn', '9783446469471'), {
      'checkdigits.correct': '9783446469471',
      'checkdigits.isbn_prefix': '978',
      'checkdigits.isbn_group': '3',
      'checkdigits.isbn_publisher': '44646947',
      'checkdigits.check_digit': '1',
    });
    final french = (checkDigitNumbers['isbn']!).complete('9791012345670');
    expect((await sections('isbn', french))['checkdigits.isbn_group'], '10');
  });

  test('deutsche IBAN: Bank aus dem Verzeichnis', () async {
    expect(
      await sections('iban', 'DE89370400440532013000'),
      allOf(
        containsPair('common_country_Germany', 'DE'),
        containsPair('checkdigits.iban_bank', '37040044'),
        containsPair('checkdigits.account_number', '0532013000'),
        containsPair('checkdigits.iban_bank_name', startsWith('Commerzbank')),
        containsPair('checkdigits.iban_bank_city', endsWith('Köln')),
        containsPair('checkdigits.iban_bank_bic', startsWith('COBADE')),
      ),
    );
    final unknown = checkDigitNumbers['iban']!.complete(
      'DE00999999990532013000',
    );
    expect(
      await sections('iban', unknown),
      containsPair('checkdigits.iban_bank_unknown', '99999999'),
    );
  });

  test('fehlende Stellen: unbekannte Bankleitzahlen stehen extra', () async {
    Future<ToolOutput> run(String pattern) => runOk(_missing, {
      'member': 'iban',
      'number': pattern,
    }, assets: libAssets);
    final known = await run('DE893704004405320130??');
    expect(known, isA<TextOutput>());
    expect(known.copy, contains('DE89370400440532013000'));
    final unknown = await run('DE??999999990532013000') as SectionsOutput;
    expect(
      [for (final s in unknown.sections) s.labelKey],
      ['result', 'checkdigits.iban_banks_unknown'],
    );
    expect(unknown.sections.first.output.copy, startsWith('DE'));
  });

  test('IBAN: auch das Land darf fehlen', () async {
    final output = await runOk(_missing, {
      'member': 'iban',
      'number': '?O9386011117947',
    });
    expect(output.copy, 'NO9386011117947');
  });

  test('Kreditkarte und Banknote mit Einzelheiten', () async {
    expect(
      await sections('creditcard', '4111111111111111'),
      allOf(
        containsPair('checkdigits.card_industry_4', '4'),
        containsPair('checkdigits.card_issuer', 'Visa'),
      ),
    );
    expect(
      await sections('creditcard', '9955755088135740932'),
      containsPair('checkdigits.correct', '9955755088135740932'),
      reason: '19 Ziffern passen nicht in 64 Bit',
    );
    expect(
      await sections('euro', 'NA3509770816'),
      containsPair('common_country_Austria', 'NA'),
    );
    expect(
      await sections('euro', 'N61137837714'),
      containsPair('common_country_Austria', 'N'),
    );
  });

  for (final (tool, member, number, code) in const [
    (_check, 'ean', '', 'error_field_missing'),
    (_check, 'ean', '123', 'error_checkdigits_length'),
    (_check, 'ean', '1234567X', 'error_checkdigits_character'),
    (_check, 'iban', 'DE893704004405320130001', 'error_checkdigits_length'),
    (_check, 'iban', 'D', 'error_checkdigits_length'),
    (_check, 'euro', '123456789012', 'error_checkdigits_character'),
    (_digit, 'iban', 'D', 'error_checkdigits_too_short'),
    (_digit, 'imei', '123', 'error_checkdigits_length_without'),
    (_missing, 'imei', '', 'error_field_missing'),
    (_missing, 'imei', '123456789012345', 'error_checkdigits_nothing_missing'),
    (_missing, 'imei', '???456789012345', 'error_checkdigits_too_many'),
    (_missing, 'imei', '?23', 'error_checkdigits_length'),
    (_missing, 'iban', '??9', 'error_checkdigits_none_found'),
    (_missing, 'euro', '1?1137837714', 'error_checkdigits_character'),
  ]) {
    test('$tool $member "$number": $code', () async {
      final error = await runErr(tool, {'member': member, 'number': number});
      expect(error.code, code);
      expect(error.fields['field'], 'number');
    });
  }

  test('Daten: IBAN-Längen und Bankleitzahlen', () async {
    expect(ibanCountries, hasLength(100));
    for (final MapEntry(:key, :value) in ibanCountries.entries) {
      expect(value.length, inInclusiveRange(15, 34), reason: key);
    }
    expect(ibanCountries['DE']!.length, 22);
    final banks = (await loadGermanBanks(libAssets))!;
    expect(banks, hasLength(3549));
    final odd = RegExp(r'[^\x20-\x7EäöüÄÖÜß]');
    for (final MapEntry(:key, :value) in banks.entries) {
      expect(key, matches(RegExp(r'^\d{8}$')));
      expect('${value.name}${value.city}${value.bic}', isNot(contains(odd)));
    }
    expect(await loadGermanBanks(null), isNull);
  });

  test('ähnliche Nummern behalten Prüfziffer und Land', () {
    final iban = checkDigitNumbers['iban']!;
    for (final number in similarNumbers(iban, 'NO9386011117946')) {
      expect(number, startsWith('NO93'));
    }
  });
}
