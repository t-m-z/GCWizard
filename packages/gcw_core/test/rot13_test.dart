import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/rotation_rot13/run.dart';
import 'package:test/test.dart';

/// Falltabelle als typisierte Records (TEST-026).
///
/// Warum kein `Map<String, Object?>`? Ein Tippfehler wie `'inpt'` würde erst
/// zur Laufzeit auffallen und dann wie ein Testfehler aussehen.
typedef Rot13Case = ({String name, String input, String mode, String expected});

void main() {
  final ctx = RunContext();
  final entry = createEntry();

  Future<String> run(String input, String mode) async {
    final events = await entry.runValues({
      'input': input,
      'mode': mode,
    }, ctx).toList();
    expect(events, hasLength(1));
    return _text((events.single as RunDone).output);
  }

  final cases = <Rot13Case>[
    (
      name: 'encode: Hello -> Uryyb',
      input: 'Hello',
      mode: 'encode',
      expected: 'Uryyb',
    ),
    (
      name: 'decode: Uryyb -> Hello',
      input: 'Uryyb',
      mode: 'decode',
      expected: 'Hello',
    ),
    (name: 'decode: nop -> abc', input: 'nop', mode: 'decode', expected: 'abc'),
    (
      name: 'Sonderzeichen bleiben',
      input: 'a-b!',
      mode: 'encode',
      expected: 'n-o!',
    ),
  ];

  for (final c in cases) {
    test(c.name, () async => expect(await run(c.input, c.mode), c.expected));
  }

  test('Codec ist eine Tool-Art, kein Schalter im Tool (T5)', () {
    expect(entry.tool, isA<CodecTool<Object?>>());
    expect(entry.definition.codec, isTrue);
    expect(entry.definition.acceptedKeys, containsAll(['input', 'mode']));
  });

  test('ohne mode gilt sichtbar encode', () async {
    final events = await entry.runValues({'input': 'abc'}, ctx).toList();
    expect(_text((events.single as RunDone).output), 'nop');
  });

  test('Zeitlimit ist ein typisierter Fehler', () {
    final error = AppException.limit(kind: LimitKind.time);
    expect(error.kind, ErrorKind.limit);
    expect(error.limitKind, LimitKind.time);
  });

  test(
    'zweite Ausgabe: Tabelle mit allen 26 Rotationen (TableOutput)',
    () async {
      final events = await entry.runValues({'input': 'abc'}, ctx).toList();
      final sections =
          ((events.single as RunDone).output as SectionsOutput).sections;
      final table = sections[1].output as TableOutput;
      expect(sections[1].labelKey, 'rotation_rot13.all_rotations');
      expect(table.columnKeys, hasLength(2));
      expect(table.rows, hasLength(26));
      expect(table.rows[0], ['0', 'abc']);
      expect(table.rows[13], ['13', 'nop']);
    },
  );
}

/// Text der ersten Ausgabe (Abschnitt „Ergebnis“).
String _text(ToolOutput output) =>
    ((output as SectionsOutput).sections.first.output as TextOutput).value;
