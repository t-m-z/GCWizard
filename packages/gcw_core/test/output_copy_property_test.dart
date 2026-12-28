// Eigenschaftstest je ToolOutput-Variante (TEST-037, OUT-002, OUT-003):
// `copy` ist exakt (Zahl: Rückparsen gleich), und „Kopieren“ liefert `copy`,
// nicht `display`. Ohne Zusatzpaket: feste Startzahl, damit Fehlschläge
// reproduzierbar sind.
import 'dart:math';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

/// Was die App beim Kopieren in die Zwischenablage schreibt (OUT-003).
String? clipboardText(ToolOutput output) => output.copy;

void main() {
  final random = Random(20261207);

  test('NumberOutput: copy liest sich als derselbe Wert zurück', () {
    for (var i = 0; i < 500; i++) {
      final value = switch (i % 3) {
        0 => random.nextInt(1 << 32) - (1 << 31),
        1 => (random.nextDouble() - 0.5) * pow(10, random.nextInt(30) - 10),
        _ => random.nextInt(1000) / (1 + random.nextInt(97)),
      };
      final output = NumberOutput(value);
      expect(num.parse(output.copy), value, reason: '${output.copy}');
      expect(output.copy, isNot(contains(',')));
      expect(clipboardText(output), output.copy);
    }
  });

  test('NumberOutput: gerundete Anzeige gelangt nie in die Zwischenablage', () {
    const output = NumberOutput(212.00000000000003);
    expect(output.display, isNot(output.copy));
    expect(clipboardText(output), isNot(output.display));
  });

  test('TextOutput: copy ist der Wert, auch wenn display abweicht', () {
    for (var i = 0; i < 100; i++) {
      final text = String.fromCharCodes(
        List.generate(1 + random.nextInt(20), (_) => 32 + random.nextInt(95)),
      );
      final output = TextOutput(text, display: '«$text»');
      expect(clipboardText(output), text);
      expect(output.display, isNot(text));
    }
  });

  test('TableOutput: copy ist exakt, Zellen bleiben unverändert', () {
    final rows = [
      for (var r = 0; r < 20; r++) ['$r', '${random.nextDouble()}', 'z$r'],
    ];
    final output = TableOutput(['a', 'b', 'c'], rows);
    final lines = output.copy.split('\n');
    expect(lines, hasLength(21));
    expect([for (final l in lines.skip(1)) l.split('\t')], rows);
  });

  test('SectionsOutput: copy = Abschnitts-copy, nicht display', () {
    final parts = [
      for (var i = 0; i < 5; i++) NumberOutput(random.nextDouble() * 1e6),
    ];
    final output = SectionsOutput([
      for (var i = 0; i < parts.length; i++)
        (labelKey: 'k$i', output: parts[i]),
    ]);
    expect(output.copy, parts.map((p) => p.copy).join('\n\n'));
  });

  test('CustomOutput: copy und display bleiben getrennt', () {
    const output = CustomOutput(
      kind: 'k',
      data: {},
      copy: 'exakt',
      display: 'schön',
    );
    expect(clipboardText(output), 'exakt');
    expect(output.display, 'schön');
  });
}
