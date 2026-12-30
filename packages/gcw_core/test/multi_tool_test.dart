// Multitool: Auswahl, Schlüssel und jeder Decoder der Standardauswahl.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<SectionsOutput> _run(
  String input, {
  String key = '',
  String decoders = '',
}) async => await runOk('multi_tool', {
  'input': input,
  'key': key,
  'decoders': decoders,
}, assets: libAssets) as SectionsOutput;

List<Map<String, Object?>> _texts(SectionsOutput output) => [
  for (final section in output.sections)
    if (section.output case CustomOutput(:final data))
      ...(data['decodings']! as List<Object?>).cast(),
];

Future<String?> _one(String decoder, String input, {String key = ''}) async =>
    _texts(await _run(input, key: key, decoders: decoder)).firstOrNull?['text']
        as String?;

void main() {
  test('jeder Decoder mit einem Beispiel', () async {
    for (final (decoder, input, expected) in [
      ('rotation shift=13', 'Uryyb', 'Hello'),
      ('rot5', '678', '123'),
      ('rot18', 'Uryyb 6', 'Hello 1'),
      ('rot47', 'w6==@', 'Hello'),
      ('reverse', 'olleH', 'Hello'),
      ('atbash', 'Svóol', 'HELLO'),
      ('alphabet_values', '8-5-12-12-15', 'HELLO'),
      ('asciivalues', '72 101 108 108 111', 'Hello'),
      ('romannumbers', 'XIV ix', '14 9'),
      ('romannumbers rule=addition', 'XIV', '16'),
      ('chronogram', 'MaX', '1010'),
      ('vanity_multitap', '4433555 555666', 'HELLO'),
      ('numeralbases from=2', '101 777 11', '5 3'),
      ('numeralbases', 'ff', '255'),
      ('base base=base16', '48656c6c6f', 'Hello'),
      ('base base=base32', 'JBSWY3DP', 'Hello'),
      ('base', 'SGVsbG8=', 'Hello'),
      ('polybios', '23 15 31 31 34', 'HELLO'),
      ('keyboard_numbers', '!"§', '123'),
      ('enclosedareas', '4 80', '1 3'),
      ('enclosedareas four=open', '4 80', '0 3'),
      ('gccode', '1000', 'GC3E8'),
      ('gccode direction=to_id', 'GC3E8', '1000'),
      ('segmentdisplay', 'bc abdeg', '12'),
      ('beghilos', 'hELLO', '07734'),
      ('beghilos direction=to_letters', '07734', 'hELLO'),
      ('kenny', 'mfpmff', 'hi'),
      ('braille', '1 12 14', 'abc'),
      ('bacon', 'AABBBAABAA', 'HE'),
      ('bacon signs=01', '0011100100', 'HE'),
      ('bcd', '0001 0010', '12'),
      ('ita2', '10100 00001', 'HE'),
      ('deadfish', 'iissso', '0'),
      ('cow', 'MoO MoO OOM', '2'),
      ('atomicnumberstotext', 'H He', '1 2'),
      ('atomicnumberstotext direction=to_symbols', '1 2', 'HHe'),
    ]) {
      expect(await _one(decoder, input), expected, reason: decoder);
    }
  });

  test('Schlüssel: nur Decoder, die ihn verwenden', () async {
    expect(await _one('vigenere', 'RIJVS'), isNull);
    expect(await _one('vigenere', 'RIJVS', key: 'KEY'), 'HELLO');
    expect(await _one('reverse', 'abc', key: 'KEY'), isNull);
    // Darf, muss aber nicht: eine Eingabe für das Programm.
    expect(await _one('brainfk', ',.', key: 'A'), 'A');
    final ids = {
      for (final text in _texts(await _run('ABCDEFGH', key: 'KEY')))
        text['decoder'],
    };
    expect(ids, containsAll(['vigenere', 'playfair', 'onetimepad', 'ragbaby']));
    expect(ids, isNot(contains('rotation')));
  });

  test('Bilder stehen hinter den Texten', () async {
    final output = await _run('10\n11', decoders: 'binary2image\nreverse');
    expect(output.sections.map((s) => s.labelKey), [
      'multi_tool.results',
      'tool.binary2image',
    ]);
    expect(output.sections.last.output, isA<BinaryOutput>());
    final wasd = await _run('SDWASD', decoders: 'wasd');
    expect(wasd.sections.single.output, isA<SceneOutput>());
  });

  test('was nichts sagt, fehlt', () async {
    expect(await _one('rotation', '12 34'), isNull);
    expect(await _one('keyboard_numbers', 'Hello'), isNull);
    // Bytes, aber kein UTF-8.
    expect(await _one('base base=base16', 'ff fe'), isNull);
  });

  test('derselbe Decoder mehrmals, in der gewählten Reihenfolge', () async {
    final output = await _run(
      'abc',
      decoders: 'rotation shift=2\n\nreverse\nrotation shift=1',
    );
    expect(
      [for (final text in _texts(output)) text['text']],
      ['cde', 'cba', 'bcd'],
    );
    expect(output.copy, 'rotation 2: cde\nreverse: cba\nrotation 1: bcd');
  });

  test('Standardauswahl: Reihenfolge und Startwerte', () async {
    final entries = standardInstances(multiToolMembers);
    expect(entries.first.toString(), 'rotation shift=1');
    expect(entries, hasLength(100));
    // Gewöhnlicher Text darf nirgends hängen bleiben oder abbrechen.
    for (final input in [
      'Hello World!',
      '+[]',
      '12 34 56',
      '\u0000 ß 😀',
      ' ',
    ]) {
      await _run(input);
      await _run(input, key: 'Key 1');
    }
  });

  test('jede Zeile lässt sich wieder lesen', () {
    for (final entry in standardInstances(multiToolMembers)) {
      final read = MultiToolInstance.read('$entry', multiToolMembers)!;
      expect(read.member, entry.member);
      expect(read.values, entry.values);
    }
  });

  test('Titel nennen die Einstellungen', () {
    String title(String line) => MultiToolInstance.read(
      line,
      multiToolMembers,
    )!.title((key) => englishTexts[key]!);
    expect(title('reverse'), 'Reverse');
    expect(title('rotation shift=3'), endsWith(' (3)'));
    expect(title('base base=base32'), contains('32'));
  });

  test('Polybios: Zeichen für Zeilen und Spalten statt Ziffern', () async {
    expect(await _one('polybios', 'DF AA', key: 'ADFGX'), 'HA');
    expect(await _one('polybios', 'AA XX', key: 'ADFGVX'), 'A9');
    expect(await _one('polybios', '11', key: 'KEY'), isNull);
  });

  test('unbekannter Decoder, falsche Einstellung', () async {
    for (final line in [
      'zzz',
      'rotation shift=99',
      'rotation shift',
      'base base=base7',
      'reverse x=1',
    ]) {
      final error = await runErr('multi_tool', {
        'input': 'a',
        'key': '',
        'decoders': 'rot5\n$line',
      });
      expect(error.code, 'error_choice_unknown', reason: line);
      expect(error.fields, {'field': 'decoders', 'value': line});
    }
  });

  test('Koordinate mit Ort und dem Ellipsoid des Feldes', () async {
    const utm = '33 U 391404.0164 5817700.0000';
    final latitudes = <double>[];
    for (final ellipsoid in ['WGS84', 'Bessel 1841']) {
      final output = await runOk('multi_tool', {
        'input': utm,
        'decoders': 'coordinate',
        'ellipsoid': ellipsoid,
      }, assets: libAssets) as SectionsOutput;
      final single = await runOk('coordinate_format', {
        'input': utm,
        'format': 'coords_utm',
        'ellipsoid': ellipsoid,
      });
      final point = switch (single) {
        SectionsOutput(:final sections) =>
          sections.map((s) => s.output).whereType<CoordinateOutput>().first,
        _ => single as CoordinateOutput,
      }.coordinate;
      final found = _texts(output).single;
      expect(found['latitude'], point.latitude);
      expect(found['longitude'], point.longitude);
      expect(found['text'], matches(RegExp(r"^N 52° \d\d\.\d{3}' E 013°")));
      latitudes.add(point.latitude);
    }
    expect((latitudes.first - latitudes.last).abs(), greaterThan(1e-4));
  });

  test('alle Einstellungen haben Startwert und Text', () {
    for (final member in multiToolMembers) {
      for (final option in member.options) {
        expect(option.defaultValue, isNotNull, reason: member.id);
        expect(englishTexts, contains(option.labelKey), reason: member.id);
        if (option.kind case ChoiceFieldKind(:final options)) {
          for (final choice in options) {
            expect(englishTexts, contains(choice.labelKey), reason: member.id);
          }
        }
      }
    }
  });
}
