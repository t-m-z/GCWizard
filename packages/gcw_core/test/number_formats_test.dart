// Zahlensysteme, IEEE 754, IP-Adressen und UFI: die Fälle der alten App, dazu
// berichtigte und neue.
import 'package:gcw_core/domain/numeral_bases/numeral_bases.dart';
import 'package:gcw_core/domain/ufi/ufi.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/numbers/ieee754/run.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> decode(String id, Map<String, Object?> values) async =>
      (await runOk(id, {...values, 'mode': 'decode'})).copy;
  Future<String?> encode(String id, Map<String, Object?> values) async =>
      (await runOk(id, values)).copy;

  test('Nachkommastellen und ungültige Eingaben', () {
    for (final (input, from, to, expected) in [
      ('0.5', 10, 2, '0.1'),
      ('-0.5', 10, 2, '-0.1'),
      ('0.1', 3, 10, '0.333333333333333'),
      ('0,1', 10, 3, '0.00220022002200220022002200220022'),
      // Die alte App las hier die Schreibweise 3.7e-9 falsch.
      ('0.0000001', 16, 10, '0.0000000037252902984619140625'),
      ('2A.', 16, 10, '42'),
      ('.8', 16, 10, '0.5'),
      ('0.5', 10, -2, '1.1'),
      ('1.1', -2, 10, '0.5'),
      ('-0.5', 10, -10, '0.5'),
      // Die alte App nahm Leerzeichen und mehrere Punkte hin.
      ('12 3', 16, 10, ''),
      ('1.2.3', 10, 2, ''),
      ('4-2', 10, 2, ''),
      ('-', 10, 2, ''),
      ('.', 10, 2, ''),
      ('ä', 16, 10, ''),
    ]) {
      expect(
        convertBase(input, from, to),
        expected,
        reason: '$input $from $to',
      );
    }
  });

  test('Zurückrechnen ergibt wieder die Eingabe', () {
    for (final text in ['42.42', '-0.1', '3.14159', '0.0001', '1234.5678']) {
      for (var base = -62; base <= 62; base++) {
        if (base.abs() < 2) continue;
        final there = convertBase(text, 10, base);
        expect(convertBase(there, base, 10), text, reason: '$there ($base)');
      }
    }
  });

  test('Binär und Hexadezimal', () async {
    expect(await encode('binary', {'input': '42 5'}), '00101010 00000101');
    expect(await encode('binary', {'input': '42', 'length': 0}), '101010');
    expect(await decode('binary', {'input': '101010 101'}), '42 5');
    expect(await encode('hexadecimal', {'input': '42 5'}), '2A 05');
    expect(await encode('hexadecimal', {'input': '-5'}), '-05');
    expect(await decode('hexadecimal', {'input': '2a  ff'}), '42 255');
    expect(
      await decode('hexadecimal', {'input': 'FFFFFFFFFFFFFFFFFF'}),
      '4722366482869645213695',
    );
    expect(await encode('binary', {'input': ''}), '');
    final error = await runErr('binary', {'input': '12', 'mode': 'decode'});
    expect(error.code, 'error_numeral_base_number');
    expect(error.fields['number'], '12');
  });

  test('Zahlensysteme', () async {
    final table =
        await runOk('numeralbases', {'input': '2A 10'}) as TableOutput;
    expect(table.rows, hasLength(20));
    expect(table.rows.first, ['2', '101010 10000']);
    expect(table.rows[8], ['10', '42 16']);
    Future<String?> single(String input, int from, int to) => encode(
      'numeralbases',
      {'input': input, 'from': from, 'output': 'single', 'to': to},
    );
    expect(await single('g', 62, 10), '42');
    expect(await single('42', 10, -2), '1111110');
    // Ein Minus davor ist ein Vorzeichen, zwischen Zahlen trennt es.
    expect(await single('-42', 10, 16), '-2A');
    expect(await single('42-10;5', 10, 16), '2A A 5');
    expect(
      (await runErr('numeralbases', {'input': '5', 'from': 1})).code,
      'error_numeralbases_base',
    );
    expect(
      (await runErr('numeralbases', {'input': '-5', 'from': -8})).code,
      'error_numeral_base_negative',
    );
  });

  test('IEEE 754 schreiben', () async {
    for (final (input, bits) in [
      ('0', '00000000000000000000000000000000'),
      ('1', '00111111100000000000000000000000'),
      ('-1.0', '10111111100000000000000000000000'),
      ('1,02', '00111111100000101000111101011100'),
      ('54.23456', '01000010010110001111000000110000'),
      ('1e99', '01111111100000000000000000000000'),
    ]) {
      expect(await encode('ieee754', {'input': input}), bits);
    }
    expect(
      await encode('ieee754', {'input': '0.2', 'bits': 'double'}),
      '0011111111001001100110011001100110011001100110011001100110011010',
    );
    expect(
      await encode('ieee754', {'input': '1', 'endian': 'little'}),
      '00000000000000001000000000111111',
    );
    expect(
      (await runErr('ieee754', {'input': 'abc'})).code,
      'error_ieee754_number',
    );
  });

  test('IEEE 754 lesen, auch die Sonderfälle', () async {
    expect(
      await decode('ieee754', {
        'input': '00000000 00000000 10000000 00111111',
        'endian': 'little',
      }),
      '1.0',
    );
    String bits(String hex) => [
      for (final digit in hex.split(''))
        int.parse(digit, radix: 16).toRadixString(2).padLeft(4, '0'),
    ].join();
    for (final (hex, value) in [
      ('3f828f5c', '1.0199999809265137'),
      // Die alte App ergab hier 5.9e-39, 3.4e+38 und 5.9e-39.
      ('00000000', '0.0'),
      ('80000000', '-0.0'),
      ('7f800000', '∞'),
      ('ff800000', '-∞'),
      ('7fc00000', 'NaN'),
      ('00000001', '1.401298464324817e-45'),
      ('7f7fffff', '3.4028234663852886e+38'),
      ('3c00', '1.0'),
      ('c000', '-2.0'),
      ('7bff', '65504.0'),
      ('0001', '5.960464477539063e-8'),
      ('4045000000000000', '42.0'),
      ('0000000000000001', '5e-324'),
      ('7fefffffffffffff', '1.7976931348623157e+308'),
      // Werte aus https://en.wikipedia.org/wiki/Quadruple-precision_floating-point_format
      ('3fff0000000000000000000000000000', '1.0'),
      ('c0000000000000000000000000000000', '-2.0'),
      (
        '7ffeffffffffffffffffffffffffffff',
        '1.189731495357231765085759326628007e+4932',
      ),
      (
        '00010000000000000000000000000000',
        '3.362103143112093506262677817321753e-4932',
      ),
      (
        '00000000000000000000000000000001',
        '6.475175119438025110924438958227647e-4966',
      ),
      (
        '3ffd5555555555555555555555555555',
        '0.3333333333333333333333333333333333',
      ),
      ('00000000000000000000000000000000', '0.0'),
    ]) {
      expect(decodeIeee754(bits(hex)), value, reason: hex);
    }
    expect(
      (await runErr('ieee754', {'input': '0101', 'mode': 'decode'})).code,
      'error_ieee754_bits',
    );
  });

  Future<Map<String, String>> network(
    String id,
    Map<String, Object?> values,
  ) async => {
    for (final row
        in (((await runOk(id, values)) as SectionsOutput).sections.first.output
                as TableOutput)
            .rows)
      row[0].split('.').last: row[1],
  };

  test('IP-Adresse und Netzmaske', () async {
    // Beispiel der alten App: 192.162.1.188/27.
    for (final (address, mask) in [
      ('192.162.1.188', '27'),
      ('192.162.1.188', '/27'),
      ('192.162.1.188', '255.255.255.224'),
      (
        '11000000.10100010.00000001.10111100',
        '11111111111111111111111111100000',
      ),
    ]) {
      expect(await network('ipaddress', {'address': address, 'mask': mask}), {
        'mask': '255.255.255.224 (27)',
        'network': '192.162.1.160/27',
        'broadcast': '192.162.1.191',
        'first': '192.162.1.161',
        'last': '192.162.1.190',
        'class': 'C',
        'total': '32',
        'usable': '30',
      });
    }
    final all = await network('ipaddress', {
      'address': '255.255.255.255',
      'mask': '0',
    });
    expect(all['last'], '255.255.255.254');
    expect(all['total'], '4294967296');
    expect(all['class'], 'E');
    final pair = await network('ipaddress', {'mask': '31'});
    expect(
      (pair['first'], pair['last'], pair['usable']),
      ('192.168.1.10', '192.168.1.11', '2'),
    );
    expect((await network('ipaddress', {'mask': '32'}))['first'], '-');
    for (final (values, code) in [
      ({'address': '192.168.1'}, 'error_ip_address'),
      ({'address': '192.168.1.256'}, 'error_ip_address'),
      ({'mask': '33'}, 'error_subnet_mask'),
      ({'mask': '255.0.255.0'}, 'error_subnet_mask'),
      ({'mask': ''}, 'error_subnet_mask'),
    ]) {
      expect((await runErr('ipaddress', values)).code, code);
    }
  });

  test('kleinstes gemeinsames Netz', () async {
    const id = 'ipaddress_minimumsubnet';
    expect((await network(id, {}))['network'], '192.168.0.0/22');
    for (final (a, b, net) in [
      ('10.0.0.1', '10.0.0.1', '10.0.0.1/32'),
      ('10.0.0.1', '10.0.0.0', '10.0.0.0/31'),
      ('0.0.0.0', '255.255.255.255', '0.0.0.0/0'),
      ('128.0.0.0', '127.255.255.255', '0.0.0.0/0'),
    ]) {
      expect((await network(id, {'first': a, 'second': b}))['network'], net);
    }
  });

  test('UFI hin und zurück', () async {
    for (final (country, number, formulation, ufi) in _ufis) {
      final id = switch (country) {
        '' => 'company',
        'EL' => 'gr',
        _ => country.toLowerCase(),
      };
      expect(
        await encode('ufi', {
          'country': id,
          'number': '$country$number',
          'formulation': formulation,
        }),
        ufi,
        reason: '$country$number',
      );
      final parts = ((await runOk('ufi', {
        'mode': 'decode',
        'ufi': ufi,
      })) as SectionsOutput).sections;
      final prefix = const {'EL': 'GR', 'XN': 'GB'}[country] ?? country;
      expect(parts.first.output.copy, '$prefix$number');
      expect(parts.last.output.copy, '$formulation');
    }
  });

  test('UFI mit führenden Nullen und Buchstaben', () {
    // Bei diesen Nummern meldete die alte App beim Entschlüsseln einen Fehler
    // oder stellte die Zeichen um (Spanien).
    for (final (id, number) in [
      ('ES', 'A1234567B'),
      ('ES', '00000001A'),
      ('CY', '00000001A'),
      ('FR', '00000000001'),
      ('GB', 'AA001'),
      ('GB', '000000000'),
      ('IE', '0000001A'),
      ('IE', '0A00001A'),
      ('IS', '00AB12'),
      ('LT', '000000001'),
      ('NL', '000000001B01'),
      ('BE', '0000000001'),
    ]) {
      final country = ufiCountries.firstWhere((entry) => entry.id == id);
      final ufi = encodeUfi(country, number, 1)!;
      final decoded = (decodeUfi(ufi, 'ufi') as Ok<Ufi>).value;
      expect((decoded.country!.id, decoded.number), (id, number));
    }
  });

  test('ungültige UFIs', () async {
    for (final (ufi, code) in [
      ('C23S-PQ2V-AMH9', 'error_ufi_length'),
      ('C23S-PQ2V-AMH9-VVRB', 'error_ufi_characters'),
      ('C23S-PQ2V-AMH9-VVFR', 'error_ufi_checksum'),
      // Das Bit für die Version ist gesetzt.
      ('223S-PQ2V-AMH9-VVR1', 'error_ufi_content'),
    ]) {
      final error = await runErr('ufi', {'mode': 'decode', 'ufi': ufi});
      expect(error.code, code, reason: ufi);
    }
    expect(
      (await runErr('ufi', {'country': 'de', 'number': '12345'})).code,
      'error_ufi_vat',
    );
    for (final number in ['2199023255552', 'A1']) {
      expect(
        (await runErr('ufi', {'number': number})).code,
        'error_ufi_company',
      );
    }
  });
}

const _ufis = [
  ('AT', 'U12345678', 178956970, 'C23S-PQ2V-AMH9-VVRF'),
  ('BE', '0987654321', 89478485, 'U1JV-SUMH-N988-U751'),
  ('BG', '987654321', 89478485, 'A1JV-EUD3-498W-U23R'),
  ('BG', '9987654321', 252644556, '80SW-N2UD-FGRY-F6DA'),
  ('CZ', '81726354', 156920229, 'HKC1-Q7N0-DKF6-7N3E'),
  ('CZ', '978563421', 15790899, '24VQ-VGV0-WF16-7WC9'),
  ('CZ', '9785634210', 268435455, 'W3NN-SKC4-JXSS-V4WG'),
  ('CY', '12345678C', 87654321, '7EHW-3KC7-748V-S1RH'),
  ('CY', '12345678Y', 87654321, 'FEHW-3KH5-X487-SNRD'),
  ('DE', '112358132', 134217728, 'KMTT-DSP3-7FD7-6RWY'),
  ('DK', '31415926', 524544, '3FQU-5GP0-Y105-J64N'),
  ('EE', '271828182', 230087533, 'QY3Q-327C-QDPR-EE11'),
  ('FR', 'RF987654321', 134217728, '6KTT-PSK1-AFDM-KEFU'),
  ('FR', 'ZY999999999', 230087533, 'NX3Q-2263-2DP5-UQ4T'),
  ('FR', '01012345678', 268435455, 'F3NN-3K1J-EXSK-7PHY'),
  ('FR', '10012345678', 268435455, '23NN-5KKE-GXSF-7MD3'),
  ('GB', '987654321', 156920229, 'GJC1-S7TH-AKFK-TR8P'),
  ('GB', '999987654321', 156920229, 'CJC1-47ES-AKFS-WTFW'),
  ('GB', '999999999999', 156920229, '3JC1-47ET-6KFH-WMV8'),
  ('GB', 'ZY123', 268435455, '53NN-7KTT-1XS1-DDPH'),
  ('GB', 'AB987', 268435455, 'M3NN-7KTS-YXSK-D8UW'),
  ('XN', '987654321', 156920229, 'GJC1-S7TH-AKFK-TR8P'),
  ('XN', '999987654321', 156920229, 'CJC1-47ES-AKFS-WTFW'),
  ('XN', '999999999999', 156920229, '3JC1-47ET-6KFH-WMV8'),
  ('XN', 'ZY123', 268435455, '53NN-7KTT-1XS1-DDPH'),
  ('XN', 'AB987', 268435455, 'M3NN-7KTS-YXSK-D8UW'),
  ('GR', '567438921', 66260700, 'QNWM-9X6E-E46N-G4GJ'),
  ('EL', '567438921', 66260700, 'QNWM-9X6E-E46N-G4GJ'),
  ('FI', '18273645', 29979245, 'VWF9-CDT4-2S2N-PDTV'),
  ('HR', '16021765654', 268435455, '53NN-KKPX-SXSD-QJY7'),
  ('HU', '22334455', 238219293, 'AU06-7HHD-64QN-8RHF'),
  ('IE', '9Z54321Y', 134217728, 'GMTT-2SQN-6FDD-6TV1'),
  ('IE', '9+54321Y', 134217728, 'KMTT-2SQQ-0FDQ-6A5D'),
  ('IE', '9*54321Y', 134217728, 'GMTT-2SQR-UFD0-6TFR'),
  ('IE', '9876543Z', 230087533, 'JY3Q-R2M8-GDP2-DQRS'),
  ('IE', '9876543ZW', 230087533, 'XY3Q-S215-2DPF-DA4U'),
  ('IE', '9876543AB', 182319099, 'TUG4-PE6C-4XHP-RSAM'),
  ('IS', 'AB3D5F', 182319099, 'XUG4-WE32-RXHD-RHWU'),
  ('IS', '1ZY2BA', 268435455, '53NN-1KDC-JXSH-W6WV'),
  ('IT', '14286244833', 214783315, 'WK3F-PYSX-TXM0-K9AV'),
  ('LI', '99999', 182319099, 'CUG4-FEHP-HXHW-SC4E'),
  ('LT', '987654321', 15790899, 'W3VQ-HGW8-UF12-W7QP'),
  ('LT', '987654321098', 156920229, 'SJC1-P7FR-DKF3-Y2YC'),
  ('LU', '16726218', 214783315, 'FK3F-8YC6-1XMK-SAQ5'),
  ('LV', '39903127176', 182319099, 'WUG4-5E2S-UXHN-M5C7'),
  ('MT', '99887766', 83144621, '7KW0-SMM5-2Q7N-4K8D'),
  ('NL', '999999999B77', 96485337, 'QJ0V-J1JU-9Y8W-37TG'),
  ('NO', '958473621', 268435455, '63NN-7KPT-WXS8-WGYA'),
  ('PL', '4835978701', 19621109, 'XRMW-9HU2-PT1U-7JNN'),
  ('PT', '998776554', 30051977, 'K9WS-JKK3-WS2E-1WSC'),
  ('RO', '98', 252644556, 'E0SW-U2CF-KGR6-FRKW'),
  ('RO', '9081726354', 214783315, '2K3F-QYHK-YXMU-RTN5'),
  ('SE', '987654321098', 156920229, '1KC1-87DH-0KFR-2WGE'),
  ('SI', '12345678', 178956970, 'U23S-WQK5-AMH7-V03N'),
  ('SK', '9987654321', 252644556, 'N0SW-W2AP-FGRV-F9RH'),
  ('', '1828639338661', 156920229, 'NJC1-671A-UKF3-J0M8'),
];
