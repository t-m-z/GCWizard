// Telegrafen mit Codebuch und Chappe: Codes, Bücher, Antippen.
import 'package:gcw_core/domain/optical_telegraphs/chappe_codes.dart';
import 'package:gcw_core/domain/optical_telegraphs/chappe_scene.dart';
import 'package:gcw_core/domain/optical_telegraphs/display_code.dart';
import 'package:gcw_core/domain/optical_telegraphs/edelcrantz.dart';
import 'package:gcw_core/domain/optical_telegraphs/edelcrantz_books.dart';
import 'package:gcw_core/domain/optical_telegraphs/ohlsen.dart';
import 'package:gcw_core/domain/optical_telegraphs/ohlsen_book.dart';
import 'package:gcw_core/domain/optical_telegraphs/prussia.dart';
import 'package:gcw_core/domain/optical_telegraphs/prussia_book.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

Iterable<String> _codes(String book) => book
    .split('\n')
    .where((line) => line.contains('|'))
    .map((line) => line.substring(0, line.indexOf('|')));

String _tap(DisplayInput input, List<String> segments) =>
    segments.fold('', (text, segment) => input.tapped(text, segment));

void main() {
  group('Codebücher', () {
    for (final (name, input, book) in [
      ('Edelcrantz 1795', edelcrantzInput, edelcrantz1795),
      ('Edelcrantz 1808', edelcrantzInput, edelcrantz1808),
      ('Edelcrantz, Museum', edelcrantzInput, edelcrantzMuseum),
      ('Ohlsen', ohlsenInput, ohlsenBook),
      ('Preußen', prussiaInput, prussiaBook),
    ]) {
      test('$name: jeder Code ist ein Zeichen und zurück', () {
        for (final code in _codes(book)) {
          final display = input.readDisplay(code);
          expect(display, isNotNull, reason: code);
          expect(input.writeDisplay(display!), code);
        }
      });
    }

    test('Codes stehen nur bei Edelcrantz 1808 mehrfach', () {
      for (final book in [
        edelcrantz1795,
        edelcrantzMuseum,
        ohlsenBook,
        prussiaBook,
      ]) {
        final codes = _codes(book).toList();
        expect(codes.toSet(), hasLength(codes.length));
      }
      expect(edelcrantzBook1808.textsOf('305'), ['k', 'kk', 'c']);
      expect(edelcrantzBook1808.textOf('305'), 'k');
    });

    test('Ziffern der Reihe nach', () {
      for (final book in [edelcrantzBook1808, edelcrantzBookMuseum]) {
        expect(book.encode('123456789'), [
          ...['001', '002', '003', '004', '005', '006', '007'],
          ...['011', '012'],
        ]);
      }
    });
  });

  test('Edelcrantz: nachts das Gegenteil', () {
    expect(edelcrantzNight('013'), '764');
    expect(edelcrantzNight('a700'), 'a077');
    expect(edelcrantzInput.readDisplay('a013'), {'t0', 'b1', 'c1', 'c2'});
  });

  test('Ohlsen: die Summe passt, jede Klappe hat eine Stellung', () {
    for (var code = 0; code < 260; code++) {
      final display = ohlsenInput.readDisplay('$code');
      if (display == null) {
        // 130 und 140 kommen mit den unteren Klappen nicht zustande.
        expect(code, greaterThan(136));
        continue;
      }
      expect(int.parse(ohlsenCode(display)), code);
      final shutters = {for (final name in display) name.substring(0, 2)};
      expect(shutters, hasLength(display.length), reason: '$code');
    }
    expect(ohlsenInput.readDisplay('230'), isNull);
    expect(ohlsenInput.readDisplay('007'), {'a1u', 'b1u'});
    expect(ohlsenInput.readDisplay('110'), {'a1o', 'a2o'});
  });

  group('Preußen', () {
    test('Schreibweisen eines Zeichens', () {
      const display = {'a3', 'a5', 'b1', 'b6', 'c3', 'c4'};
      expect(prussiaInput.readDisplay('5.374.3'), display);
      expect(prussiaInput.readDisplay('A5.3B7C4.3'), display);
      expect(prussiaInput.readDisplay('a3a5b1b6c3c4'), display);
      expect(prussiaInput.writeDisplay(display), '5.374.3');
    });

    test('Stationsnummern', () {
      expect(prussiaText('124.3'), 'CITISSIME VON STATION 12');
      expect(prussiaText('125.1'), 'AN STATION 12');
      expect(prussiaText('027'), unknownDisplay);
    });

    test('Buchstaben und Ziffern', () {
      expect(encodePrussia('Aß1'), ['010', '497', '701']);
    });
  });

  group('Chappe', () {
    test('Foy und Breguet: nur A/W und S/Z teilen sich ein Zeichen', () {
      final shared = {
        for (final letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''))
          foyBreguetCode.textsOf(foyBreguetCode.segmentsOf(letter)!).join(),
      }.where((texts) => texts.length > 1);
      expect(shared, {'AW', 'SZ'});
    });

    test('1809 als ASCII: A ist 65', () {
      expect(chappeAscii.segmentsOf('A'), chappeNumbers.segmentsOf('65'));
      expect(chappeAscii.segmentsOf(' '), chappeNumbers.segmentsOf('32'));
      expect(chappeAscii.segmentsOf('['), isNull);
    });

    test('jedes Zeichen passt zur Eingabe', () {
      for (var number = 1; number <= 92; number++) {
        final code = chappeNumbers.segmentsOf('$number')!;
        final text = chappeInput.writeDisplay(code);
        expect(chappeInput.readDisplay(text), code.toSet());
      }
    });
  });

  group('Antippen', () {
    test('Chappe: ein Flügel stellt den Balken, je Ende nur einer', () {
      expect(
        _tap(chappeInput, ['1l']),
        chappeInput.writeDisplay(['10', '50', '1l']),
      );
      expect(chappeInput.current(_tap(chappeInput, ['1l', '1r', '5a'])), {
        '10',
        '50',
        '1r',
        '5a',
      });
      expect(chappeInput.current(_tap(chappeInput, ['1l', '40'])), {
        '40',
        '80',
      });
      expect(_tap(chappeInput, ['1l', '10']), '');
    });

    test('Ohlsen: eine Klappe hat eine Stellung', () {
      expect(_tap(ohlsenInput, ['a1o', 'a1u', 'b2o']), '023');
    });

    test('Preußen: je Seite ein Flügel', () {
      expect(_tap(prussiaInput, ['a4', 'a5', 'a1', 'b3']), '5.130');
    });

    test('Edelcrantz schreibt Codes', () {
      expect(_tap(edelcrantzInput, ['c1', 'c2', 'b1']), '013');
      expect(edelcrantzInput.tapped('013 ', 't0'), '013 a000');
    });

    test('jedes Segment ist antippbar', () {
      for (final input in [
        ...[chappeInput, foyBreguetInput, edelcrantzInput],
        ...[ohlsenInput, prussiaInput],
      ]) {
        final ids = {for (final s in input.scene(const {}).shapes) ?s.id};
        expect(ids, input.segments.toSet());
      }
    });
  });
}
