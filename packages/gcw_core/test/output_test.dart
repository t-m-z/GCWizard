// Ausgabe: Anzeigewert und Kopierwert getrennt (OUT-001…007, ADR-0046).
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  group('Standard: display == copy (OUT-001)', () {
    test('Text', () {
      const o = TextOutput('abc');
      expect(TextOutput.marked('abc', const [(start: 0, end: 1)]).copy, isNull);
      expect(o.copy, 'abc');
      expect(o.display, 'abc');
    });

    test('Text mit eigener Anzeige', () {
      const o = TextOutput('1234.5', display: '1.234,5');
      expect(o.copy, '1234.5');
      expect(o.display, '1.234,5');
    });
  });

  group('Zahl (OUT-002)', () {
    test('Ganzzahl', () {
      expect(const NumberOutput(42).copy, '42');
      expect(const NumberOutput(42).display, '42');
    });

    test('Kommazahl: copy exakt, display gerundet', () {
      const o = NumberOutput(212.00000000000003);
      expect(o.copy, '212.00000000000003');
      expect(o.display, '212');
      expect(double.parse(o.copy), 212.00000000000003);
    });

    test('keine Locale und keine Tausendertrennung', () {
      const o = NumberOutput(1234567.891);
      expect(o.copy, '1234567.891');
      expect(o.display, isNot(contains(',')));
      expect(o.display, isNot(contains(' ')));
    });

    test('sehr kleine/große Werte sind rücklesbar', () {
      for (final v in <num>[1e-9, 1.5e21, -0.000123, 9007199254740993]) {
        expect(num.parse(NumberOutput(v).copy), v);
      }
    });
  });

  group('Tabelle (OUT-006, A-39)', () {
    final table = TableOutput(
      ['col_a', 'col_b'],
      [
        ['1', 'x'],
        ['2', 'y'],
      ],
    );

    test('copy = TSV mit Kopfzeile', () {
      expect(table.copy, 'col_a\tcol_b\n1\tx\n2\ty');
    });

    test('Textschlüssel in Zellen stehen nicht in display', () {
      final table = TableOutput(
        ['col_a', 'col_b', 'col_c'],
        [
          ['key_x', '1', 'x'],
          ['key_y', '2', ''],
        ],
        translatedColumns: const {0},
      );
      expect(table.copy, 'col_a\tcol_b\tcol_c\nkey_x\t1\tx\nkey_y\t2\t');
      expect(table.display, '1 x, 2');
    });

    test('display = copy (exakte Zellen, kein Sonderformat)', () {
      expect(table.display, table.copy);
    });
  });

  group('Abschnitte (OUT-005, A-32)', () {
    const sections = SectionsOutput([
      (labelKey: 'result', output: TextOutput('nop')),
      (labelKey: 'other', output: NumberOutput(212.00000000000003)),
    ]);

    test('copy = Abschnitts-copy mit Leerzeile, ohne Beschriftung', () {
      expect(sections.copy, 'nop\n\n212.00000000000003');
      expect(sections.copy, isNot(contains('result')));
    });

    test('display = Abschnitts-display', () {
      expect(sections.display, 'nop\n\n212');
    });

    test('Abschnitte ohne Text entfallen beim Kopieren', () {
      const o = SectionsOutput([
        (labelKey: 'a', output: CustomOutput(kind: 'k', data: {})),
        (labelKey: 'b', output: TextOutput('t')),
      ]);
      expect(o.copy, 't');
    });

    test('nur Abschnitte ohne Text → copy == null', () {
      const o = SectionsOutput([
        (labelKey: 'a', output: CustomOutput(kind: 'k', data: {})),
      ]);
      expect(o.copy, isNull);
    });
  });

  group('CustomOutput (OUT-007)', () {
    const o = CustomOutput(
      kind: 'hanoi',
      data: {
        'disks': 3,
        'moves': [
          [1, 3],
          [1, 2],
        ],
      },
      copy: '1→3\n1→2',
      display: 'Zug 1: 1→3',
    );

    test('führt kind, data, copy und display', () {
      expect(o.kind, 'hanoi');
      expect(o.copy, '1→3\n1→2');
      expect(o.display, 'Zug 1: 1→3');
    });

    test('data ist JSON-serialisierbar', () {
      expect(jsonRoundTrips(o.data), isTrue);
    });

    test('ohne display gilt copy', () {
      const p = CustomOutput(kind: 'k', data: {}, copy: 'zug');
      expect(p.display, 'zug');
    });

    test('Grafik ohne Text: copy == null, display leer (OUT-006)', () {
      const p = CustomOutput(kind: 'bild', data: {'w': 1});
      expect(p.copy, isNull);
      expect(p.display, '');
    });
  });
}

/// `true`, wenn nur JSON-Typen (null, bool, num, String, List, Map<String,…>).
bool jsonRoundTrips(Object? v) => switch (v) {
  null || bool() || num() || String() => true,
  List() => v.every(jsonRoundTrips),
  Map() => v.keys.every((k) => k is String) && v.values.every(jsonRoundTrips),
  _ => false,
};
