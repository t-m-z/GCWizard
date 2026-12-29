import 'package:gcw_core/domain/teletypewriter/codec.dart';
import 'package:gcw_core/domain/teletypewriter/codes.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/punchtape/logic/tape.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Map<String, String> _texts(ToolOutput output) => {
  for (final (:labelKey, :output) in (output as SectionsOutput).sections)
    if (output is TextOutput) labelKey: output.value,
};

void main() {
  Future<Map<String, String>> encode(
    String code,
    String text, {
    bool back = false,
  }) async => _texts(
    (await runOk('punchtape', {
      'mode': 'encode',
      'code': code,
      'input': text,
      'mirrored': back,
    })),
  );
  Future<Map<String, String>> decode(
    String code,
    String tape, {
    String base = 'binary',
    bool figures = false,
  }) async => _texts(
    (await runOk('punchtape', {
      'mode': 'decode',
      'code': code,
      'tape': tape,
      'base': base,
      'figures': figures,
    })),
  );

  test('jeder Code wird aus dem eigenen Streifen wieder gelesen', () async {
    for (final code in teletypewriterCodes.keys) {
      const text = 'GEO CACHE';
      final front = (await encode(code, text)),
          back = (await encode(code, text, back: true));
      final expected = decodeTeletypewriter(
        encodeTeletypewriter(text, code),
        code,
      );
      expect(
        (await decode(code, front['punchtape.binary']!))['result'],
        expected,
      );
      expect(
        (await decode(
          code,
          front['punchtape.decimal']!,
          base: 'decimal',
        ))['result'],
        expected,
      );
      if (code == 'baudot') continue;
      expect(
        (await decode(code, back['punchtape.binary']!))['punchtape.rising'],
        expected,
        reason: code,
      );
    }
  });

  test('ITA-2: A sind die Löcher 1 und 2, B die Löcher 1, 4 und 5', () async {
    expect((await encode('ita2', 'AB')), {
      'punchtape.decimal': '3 25',
      'punchtape.binary': '00011 11001',
    });
    expect(
      (await encode('ita2', 'AB', back: true))['punchtape.binary'],
      '11000 10011',
    );
  });

  test('Baudot 1926 hat links die Löcher 54, rechts 123', () async {
    // B sind wie im Patent von 1888 die Löcher 3 und 4.
    expect((await encode('baudot', 'B'))['punchtape.binary'], '01001');
    expect((await encode('baudot_1888', 'B'))['punchtape.binary'], '01100');
    expect(
      readRow(tapeRow(int.parse('00110', radix: 2), 'baudot'), 'baudot', [
        1,
        2,
        3,
        4,
        5,
      ]),
      int.parse('01001', radix: 2),
    );
    final texts = (await decode('baudot', '01100 01100'));
    expect(texts['punchtape.falling'], 'BB');
    expect((await decode('baudot', '00110'))['punchtape.rising'], 'B');
  });

  test('nur Ziffernseite', () async {
    final figures = encodeTeletypewriter('49', 'ita2').skip(1);
    final tape = figures.join(' ');
    expect((await decode('ita2', tape, base: 'decimal'))['result'], 'RO');
    expect(
      (await decode('ita2', tape, base: 'decimal', figures: true))['result'],
      '49',
    );
  });

  test('Reihen mit falscher Länge oder zu großer Zahl', () async {
    for (final (base, tape) in [
      ('binary', '0011'),
      ('binary', '135'),
      ('decimal', '35'),
    ]) {
      final error = (await runErr('punchtape', {
        'mode': 'decode',
        'code': 'ita2',
        'tape': tape,
        'base': base,
      }));
      expect(error.code, 'error_display_code');
      expect(error.fields['field'], 'tape');
    }
  });

  test('Führungsloch bei sieben Löchern zwischen 4 und 3', () async {
    final feed = tapeScene(
      const {},
      'ia5',
    ).shapes.whereType<PainterCircle>().first;
    expect(feed.x, closeTo(4.55, 1e-9));
    final back = tapeScene(
      const {},
      'ia5',
      mirrored: true,
    ).shapes.whereType<PainterCircle>().first;
    expect(back.x, closeTo(3.55, 1e-9));
  });

  test('Tippen schreibt eine Reihe', () async {
    final input = tapeInput('ita2', decimal: false);
    expect(input.tapped('', 'h5'), '00001');
    expect(input.tapped('00001', 'h4'), '00011');
    expect(input.tapped('00001', 'h5'), '');
    expect(input.tapped('00001 ', 'h1'), '00001 10000');
    expect(tapeInput('ita2', decimal: true).tapped('1', 'h4'), '3');
  });
}
