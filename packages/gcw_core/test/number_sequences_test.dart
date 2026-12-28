// Zahlenfolgen: Fälle aus den Tests der alten App, dazu Grenzen und Fehler.
import 'dart:math' as math;

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/domain/number_sequences/look_and_say.dart';
import 'package:gcw_core/domain/number_sequences/members.dart';
import 'package:gcw_core/domain/number_sequences/members_data.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<List<List<String>>> _rows(
  String id,
  Map<String, Object?> values,
) async => (await runOk(id, values, assets: libAssets) as TableOutput).rows;

Future<AppException> _error(String id, Map<String, Object?> values) =>
    runErr(id, values, assets: libAssets);

void main() {
  group('n-te Zahl', () {
    for (final (member, position, expected) in [
      ('catalan', 31, '3814986502092304'),
      ('recaman', 31, '45'),
      ('lucas', 31, '1860498'),
      ('fibonacci', 31, '832040'),
      ('jacobsthal', 31, '357913941'),
      ('jacobsthal_lucas', 31, '1073741825'),
      ('pell', 31, '107578520350'),
      ('mersenne_fermat', 31, '1073741825'),
      ('mersenne', 31, '1073741823'),
      ('pell_lucas', 31, '304278004998'),
      ('fermat', 6, '4294967297'),
      ('factorial', 21, '2432902008176640000'),
      ('lychrel_numbers', 21, '1767'),
      ('primes', 1819, '15601'),
      ('busy_beaver', 4, '107'),
    ]) {
      test('$member $position', () async {
        final output = await runOk('numbersequence_nth', {
          'member': member,
          'position': position,
        }, assets: libAssets);
        expect((output as TextOutput).value, expected);
      });
    }

    test('hinter dem Ende: Fehler nennt die Grenze', () async {
      final error = await _error('numbersequence_nth', {
        'member': 'fermat',
        'position': 19,
      });
      expect(error.code, 'error_sequence_position');
      expect(error.fields, {'field': 'position', 'max': 18});
    });

    test('Position 0 gibt es nicht', () async {
      final error = await _error('numbersequence_nth', {
        'member': 'primes',
        'position': 0,
      });
      expect(error.code, 'error_field_range');
    });

    test('unbekannte Folge', () async {
      final error = await _error('numbersequence_nth', {'member': 'nope'});
      expect(error.code, 'error_member_unknown');
    });
  });

  group('Zahl finden', () {
    for (final (member, number, position) in [
      ('catalan', '3814986502092304', 31),
      ('recaman', '45', 31),
      ('lucas', '1860498', 31),
      ('fibonacci', '832040', 31),
      ('jacobsthal', '357913941', 31),
      ('jacobsthal_lucas', '1073741825', 31),
      ('pell', '107578520350', 31),
      ('mersenne_fermat', '1073741825', 31),
      ('mersenne', '1073741823', 31),
      ('pell_lucas', '304278004998', 31),
      ('fermat', '4294967297', 6),
      ('factorial', '2432902008176640000', 21),
      ('lychrel_numbers', '1767', 21),
      ('primes', '15601', 1819),
      ('busy_beaver', '107', 4),
      // Der Anfang der Folge: Die alte App meldet hier eine Position zu wenig.
      ('fibonacci', '0', 1),
      ('fibonacci', '1', 2),
      ('lucas', '2', 1),
      ('lucas', '1', 2),
      ('lucas', '3', 3),
      ('pell', '0', 1),
      ('pell', '1', 2),
      ('pell_lucas', '2', 1),
      ('factorial', '1', 1),
      ('jacobsthal_lucas', '1', 2),
      ('primes', '0002', 1),
    ]) {
      test('$member $number', () async {
        final output = await runOk('numbersequence_check', {
          'member': member,
          'number': number,
        }, assets: libAssets);
        expect(output.copy, '$position');
      });
    }

    for (final (number, code) in [
      ('12', 'error_value_not_in_sequence'),
      ('', 'error_field_missing'),
      ('-3', 'error_sequence_not_digits'),
    ]) {
      test('Primzahlen „$number“ -> $code', () async {
        final error = await _error('numbersequence_check', {
          'member': 'primes',
          'number': number,
        });
        expect(error.code, code);
        expect(error.fields['field'], 'number');
      });
    }

    test('0 ist keine Fakultät', () async {
      final error = await _error('numbersequence_check', {
        'member': 'factorial',
        'number': '0',
      });
      expect(error.code, 'error_value_not_in_sequence');
    });
  });

  group('Bereich', () {
    for (final (member, from, expected) in [
      ('catalan', 11, '16796 58786 208012 742900 2674440 9694845'),
      ('recaman', 11, '11 22 10 23 9 24'),
      ('lucas', 11, '123 199 322 521 843 1364'),
      ('fibonacci', 11, '55 89 144 233 377 610'),
      ('jacobsthal', 11, '341 683 1365 2731 5461 10923'),
      ('jacobsthal_lucas', 11, '1025 2047 4097 8191 16385 32767'),
      ('pell', 11, '2378 5741 13860 33461 80782 195025'),
      ('mersenne_fermat', 11, '1025 2049 4097 8193 16385 32769'),
      ('mersenne', 11, '1023 2047 4095 8191 16383 32767'),
      ('pell_lucas', 11, '6726 16238 39202 94642 228486 551614'),
      ('fermat', 4, '257 65537 4294967297'),
      (
        'factorial',
        11,
        '3628800 39916800 479001600 6227020800 87178291200 1307674368000',
      ),
      ('lychrel_numbers', 11, '887 978 986 1495 1497'),
      ('primes', 11, '31 37 41 43 47 53'),
      ('busy_beaver', 1, '1 6 21 107 47176870'),
    ]) {
      test('$member ab $from', () async {
        final numbers = expected.split(' ');
        final rows = await _rows('numbersequence_range', {
          'member': member,
          'from': from,
          'to': from + numbers.length - 1,
        });
        expect(rows, [
          for (final (i, number) in numbers.indexed) ['${from + i}', number],
        ]);
      });
    }

    for (final (from, to, code, field) in [
      (5, 4, 'error_sequence_order', 'to'),
      (1, 20, 'error_sequence_position', 'to'),
      (20, 20, 'error_sequence_position', 'from'),
    ]) {
      test('$from bis $to -> $code', () async {
        final error = await _error('numbersequence_range', {
          'member': 'fermat',
          'from': from,
          'to': to,
        });
        expect((error.code, error.fields['field']), (code, field));
      });
    }
  });

  group('Zahlenlänge', () {
    for (final (member, digits, expected) in [
      ('catalan', 4, '1430 4862'),
      ('jacobsthal', 4, '1365 2731 5461'),
      ('jacobsthal_lucas', 4, '1025 2047 4097 8191'),
      ('mersenne_fermat', 4, '1025 2049 4097 8193'),
      ('mersenne', 4, '1023 2047 4095 8191'),
      ('fermat', 5, '65537'),
      ('lucas', 4, '1364 2207 3571 5778 9349'),
      ('fibonacci', 4, '1597 2584 4181 6765'),
      ('pell', 4, '2378 5741'),
      ('pell_lucas', 4, '1154 2786 6726'),
      ('factorial', 3, '120 720'),
      (
        'lychrel_numbers',
        3,
        '196 295 394 493 592 689 691 788 790 879 887 978 986',
      ),
      ('primes', 1, '2 3 5 7'),
      ('busy_beaver', 1, '1 6'),
      ('fibonacci', 1, '0 1 1 2 3 5 8'),
      ('factorial', 1, '1 1 2 6'),
      ('jacobsthal_lucas', 1, '2 1 5 7'),
    ]) {
      test('$member $digits', () async {
        final rows = await _rows('numbersequence_digits', {
          'member': member,
          'digits': digits,
        });
        expect(rows.map((row) => row[1]).join(' '), expected);
      });
    }

    test('Recamán, zwei Ziffern', () async {
      final rows = await _rows('numbersequence_digits', {
        'member': 'recaman',
        'digits': 2,
      });
      expect(
        rows.map((row) => row[1]).join(' '),
        startsWith(
          '13 20 12 21 11 22 10 23 24 25 43 62 42 63 41 18 42 17 43 16 44 15 45 14 46 79 78 77 39 78 38 79 37 80 36 81 35 82 34 83 33 84 32 85 31 86 30 87 29 88 28 89 27 90 26',
        ),
      );
    });

    for (final (member, digits, code) in [
      ('suitablenumbers', 5, 'error_sequence_digits_max'),
      ('fermat', 4, 'error_sequence_no_number'),
    ]) {
      test('$member $digits -> $code', () async {
        final error = await _error('numbersequence_digits', {
          'member': member,
          'digits': digits,
        });
        expect((error.code, error.fields['field']), (code, 'digits'));
      });
    }
  });

  group('Ziffernfolge finden', () {
    for (final (member, digits, position, start) in [
      ('catalan', '27361', 328, 73),
      ('recaman', '27361', 83076, 1),
      ('lucas', '27361', 1055, 161),
      ('fibonacci', '27361', 1162, 106),
      ('jacobsthal', '27361', 283, 74),
      ('jacobsthal_lucas', '27361', 502, 61),
      ('pell', '27361', 131, 18),
      ('mersenne_fermat', '27361', 502, 61),
      ('mersenne', '27361', 502, 61),
      ('pell_lucas', '27361', 287, 51),
      ('fermat', '23731', 9, 10),
      ('factorial', '27361', 550, 1118),
      ('lychrel_numbers', '996', 39, 2),
      ('primes', '1560', 1819, 1),
      ('busy_beaver', '17', 5, 3),
    ]) {
      test('$member $digits', () async {
        final output = await runOk('numbersequence_containsdigits', {
          'member': member,
          'digits': digits,
        }, assets: libAssets);
        final parts = output.copy!.split('\n\n');
        expect(parts.take(2), ['$position', '$start']);
        expect(parts.last.substring(start - 1), startsWith(digits));
      });
    }

    for (final (digits, code) in [
      ('999999', 'error_sequence_digits_not_found'),
      ('', 'error_field_missing'),
      ('1a', 'error_sequence_not_digits'),
    ]) {
      test('Busy Beaver „$digits“ -> $code', () async {
        final error = await _error('numbersequence_containsdigits', {
          'member': 'busy_beaver',
          'digits': digits,
        });
        expect((error.code, error.fields['field']), (code, 'digits'));
      });
    }
  });

  group('jede Folge', () {
    final ctx = RunContext(assets: libAssets);
    for (final member in numberSequenceMembers) {
      final sequence = numberSequences[member.id]!;
      // Bei Folgen mit langen Zahlen genügt der Anfang.
      final whole = sequence.maxSearchPosition == null;
      final last = whole
          ? sequence.maxPosition
          : math.min(sequence.maxSearchPosition!, 1000);

      test('${member.id}: reicht bis zur Grenze', () async {
        final items = switch (await sequenceRange(sequence, 1, last, ctx)) {
          Ok(:final value) => value,
          Err(:final error) => fail('$error'),
        };
        expect(items, hasLength(last));
        expect(items.last.position, last);
        final lengths = [for (final i in items) '${i.value}'.length];
        if (sequence.growing) {
          expect(lengths, orderedEquals([...lengths]..sort()));
        }
        if (whole && sequence.growing) {
          expect(sequence.maxDigits, lengths.last);
        }
      });
    }
  });

  test('fehlende Datei -> error_sequence_asset (io)', () async {
    final error = await runErr('numbersequence_nth', {
      'member': 'weird_numbers',
    });
    expect((error.code, error.kind), ('error_sequence_asset', ErrorKind.io));
  });

  test('ein langer Lauf lässt sich abbrechen', () async {
    final ctx = RunContext(slice: Duration.zero)..cancel();
    await expectLater(
      sequenceRange(numberSequences['primes']!, 1, 1000, ctx),
      throwsA(isA<RunCancelled>()),
    );
  });

  test('Gruppen über neun Zeichen werden geteilt', () {
    expect(lookAndSay('1' * 11), '9121');
    expect(lookAndSay('1211'), '111221');
  });

  test('alte Links und Favoriten führen zur Folge', () {
    for (final (id, tool, member) in [
      ('fibonacci_numbersequence_nth', 'numbersequence_nth', 'fibonacci'),
      (
        'NumberSequencePrimesContainsDigits_numbersequence_containsdigits',
        'numbersequence_containsdigits',
        'primes',
      ),
    ]) {
      final target = resolveTool(toolDefinitions, id)!;
      expect(target.tool.id, tool);
      expect(target.values, {'member': member});
    }
    final aliases = [
      for (final entry in toolEntries)
        if (entry.id.startsWith('numbersequence_'))
          entry.definition.aliases.map((a) => a.values['member']).toSet(),
    ];
    expect(aliases.map((a) => a.length), everyElement(37));
    expect(aliases, hasLength(5));
  });
}
