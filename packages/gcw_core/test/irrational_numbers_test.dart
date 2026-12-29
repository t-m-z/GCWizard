// Irrationale Zahlen. Bereich und Suche: Sollwerte aus den Tests der alten App.
// Erste und letzte Stellen: unabhängig nachgerechnet (GMP und MPFR).
import 'package:gcw_core/domain/irrational_numbers/members.dart';
import 'package:gcw_core/domain/irrational_numbers/members_data.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> _range(String member, int start, int length) async =>
    (await runOk('irrationalnumbers_decimalrange', {
      'member': member,
      'start': start,
      'length': length,
    }, assets: libAssets) as TextOutput).value;

Future<({num count, List<List<String>> rows})> _search(
  String digits, {
  int first = 1,
}) async {
  final output = await runOk('irrationalnumbers_search', {
    'member': 'pi',
    'digits': digits,
    'first': first,
  }, assets: libAssets) as SectionsOutput;
  final [count, table] = output.sections;
  return (
    count: (count.output as NumberOutput).value,
    rows: (table.output as TableOutput).rows,
  );
}

void main() {
  test('Daten und Quellen haben dieselben IDs', () {
    expect(irrationalNumbers.keys, irrationalNumberMembers.map((m) => m.id));
  });

  group('erste und letzte Stellen', () {
    for (final (member, first, last) in [
      ('pi', '1415926535', '6470892216'),
      ('tau', '2831853071', '2941784432'),
      ('pau', '7123889803', '4706338324'),
      ('e', '7182818284', '2454750953'),
      ('phi', '6180339887', '8209692152'),
      ('silver_ratio', '4142135623', '2037173755'),
      ('sqrt_2', '4142135623', '2037173755'),
      ('sqrt_3', '7320508075', '7757614927'),
      ('sqrt_5', '2360679774', '6419384304'),
    ]) {
      test(member, () async {
        expect(await _range(member, 1, 10), first);
        expect(await _range(member, 1111111, -10), last);
      });
    }
  });

  test('n-te Nachkommastelle', () async {
    for (final (position, digit) in [
      (1, '1'),
      (2, '4'),
      (10, '5'),
      (100, '9'),
    ]) {
      final output = await runOk('irrationalnumbers_nthdecimal', {
        'member': 'pi',
        'position': position,
      }, assets: libAssets);
      expect((output as TextOutput).value, digit);
    }
    final error = await runErr('irrationalnumbers_nthdecimal', {
      'member': 'pi',
      'position': 1111112,
    }, assets: libAssets);
    expect(error.code, 'error_irrational_position');
    expect(error.fields, {'field': 'position', 'max': 1111111});
  });

  test('Bereich vorwärts und rückwärts', () async {
    for (final (start, length, digits) in [
      (10, 0, ''),
      (1, 3, '141'),
      (50, 30, '058209749445923078164062862089'),
      (10, -1, '5'),
      (10, -10, '1415926535'),
      (50, -30, '264338327950288419716939937510'),
      // Alte App: Die letzte Stelle galt als „Index zu groß“.
      (1111111, 1, '6'),
    ]) {
      expect(await _range('pi', start, length), digits);
    }
    for (final (start, length, code, field) in [
      (1, -2, 'error_irrational_before_start', 'length'),
      (10, -11, 'error_irrational_before_start', 'length'),
      (1111112, -1, 'error_irrational_position', 'start'),
      (1111111, 2, 'error_irrational_position', 'length'),
    ]) {
      final error = await runErr('irrationalnumbers_decimalrange', {
        'member': 'pi',
        'start': start,
        'length': length,
      }, assets: libAssets);
      expect((error.code, error.fields['field']), (code, field));
    }
  });

  test('höchstens 100000 Stellen auf einmal', () async {
    expect(await _range('pi', 1111111, -100000), hasLength(100000));
    final error = await runErr('irrationalnumbers_decimalrange', {
      'member': 'pi',
      'start': 1,
      'length': 100001,
    }, assets: libAssets);
    expect(error.fields['field'], 'length');
  });

  group('Suche', () {
    for (final (digits, count, start, value) in [
      ('1', 110808, 1, null),
      ('141', 1097, 1, null),
      ('939937510', 1, 42, null),
      ('3.14', 1059, 668, '3014'),
      ('3.*14', 1059, 668, '3014'),
      ('32+14', 116, 2842, null),
      ('32{2}14', 19, 58267, '32214'),
    ]) {
      test(digits, () async {
        final hits = await _search(digits);
        final length = value?.length ?? digits.replaceAll('+', '').length;
        expect(hits.count, count);
        expect(hits.rows.first, ['$start', '${start + length - 1}', ?value]);
        expect(hits.rows, hasLength(count < 100 ? count : 100));
      });
    }

    test('weitere Funde ab einer Nummer', () async {
      final all = await _search('141');
      final rest = await _search('141', first: 100);
      expect(rest.rows.first, all.rows.last);
      expect((await _search('141', first: 1097)).rows, hasLength(1));
    });

    for (final (digits, first, code) in [
      ('', 1, 'error_irrational_no_digit'),
      ('abc', 1, 'error_irrational_no_digit'),
      ('1(', 1, 'error_irrational_pattern'),
      ('1?', 1, 'error_irrational_pattern'),
      ('19851026', 1, 'error_irrational_not_found'),
      ('141', 1098, 'error_irrational_hit'),
    ]) {
      test('Fehler bei "$digits" ab $first: $code', () async {
        final error = await runErr('irrationalnumbers_search', {
          'member': 'pi',
          'digits': digits,
          'first': first,
        }, assets: libAssets);
        expect(error.code, code);
      });
    }
  });
}
