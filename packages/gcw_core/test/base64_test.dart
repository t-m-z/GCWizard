import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/base64/run.dart';
import 'package:test/test.dart';

/// Ein Fall ist ein Record, kein `Map<String, Object?>` (TEST-026).
/// Dadurch fällt ein Tippfehler beim Kompilieren auf, nicht erst im Lauf.
typedef CodecCase = ({String name, String input, String mode, String expected});

void main() {
  final ctx = RunContext();
  final entry = createEntry();

  Future<String> run(Map<String, Object?> values) async {
    final events = await entry.runValues(values, ctx).toList();
    expect(events, hasLength(1));
    expect(events.single, isA<RunDone>());
    return ((events.single as RunDone).output as TextOutput).value;
  }

  final cases = <CodecCase>[
    (
      name: 'encode: abc -> YWJj',
      input: 'abc',
      mode: 'encode',
      expected: 'YWJj',
    ),
    (
      name: 'decode: YWJj -> abc',
      input: 'YWJj',
      mode: 'decode',
      expected: 'abc',
    ),
    (
      name: 'decode: Leerraum wird ignoriert',
      input: 'YW Jj',
      mode: 'decode',
      expected: 'abc',
    ),
    (
      name: 'decode: Füllzeichen dürfen fehlen',
      input: 'Y2FjaGU',
      mode: 'decode',
      expected: 'cache',
    ),
    (
      name: 'decode: UTF-8',
      input: 'w7xiZXI=',
      mode: 'decode',
      expected: 'über',
    ),
    (
      name: 'decode: Latin-1, wenn es kein UTF-8 ist',
      input: 'Y2FjaGUgbGllZ3Qg/GJlciBkZW0gU2ltcw==',
      mode: 'decode',
      expected: 'cache liegt über dem Sims',
    ),
  ];

  // Ein eigener Test je Fall: `--name` filtert, ein Fehler stoppt nicht den Rest.
  for (final c in cases) {
    test(c.name, () async {
      expect(await run({'input': c.input, 'mode': c.mode}), c.expected);
    });
  }

  test('decode meldet ungültige Eingabe typisiert', () async {
    final events = await entry.runValues({
      'input': '!!!',
      'mode': 'decode',
    }, ctx).toList();
    expect(events.single, isA<RunError>());
    expect((events.single as RunError).error.code, 'error_base_character');
  });
}
