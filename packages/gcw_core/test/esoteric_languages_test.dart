// Esoterische Programmiersprachen: Beispielprogramme, Generatoren, Abbrüche.
import 'package:gcw_core/domain/esoteric/brainfk_variants.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/esoteric_programs.dart';
import 'support/run_tool.dart';

typedef _Values = Map<String, Object?>;

/// Ausgabe des Programms und Textschlüssel des Abbruchs, falls es einen gab.
Future<(String, String?)> _run(
  String tool,
  String program, [
  _Values more = const {},
]) async {
  final event = await runTool(tool, {
    'mode': 'decode',
    'input': program,
    ...more,
  });
  if (event is RunError) return ('', event.error.code);
  final output = (event as RunDone).output;
  if (output is TextOutput) return (output.value, null);
  final sections = (output as SectionsOutput).sections;
  String? stopped;
  for (final section in sections) {
    if (section.labelKey == 'program.stopped') {
      stopped = (section.output as TableOutput).rows.single.first;
    }
  }
  return ((sections.first.output as TextOutput).value, stopped);
}

/// Der erste Abschnitt mit dem erzeugten Programm oder ein Fehlercode.
Future<String> _generate(
  String tool,
  String text, [
  _Values more = const {},
]) async {
  final event = await runTool(tool, {'mode': 'encode', 'input': text, ...more});
  if (event is RunError) return event.error.code;
  final output = (event as RunDone).output;
  return switch (output) {
    SectionsOutput(:final sections) =>
      (sections.first.output as TextOutput).value,
    _ => (output as TextOutput).value,
  };
}

void main() {
  test('Jedes erzeugte Programm gibt seinen Text aus', () async {
    const texts = [
      'Hallo Welt!',
      'N 52° 27.345 E 013° 09.783',
      ' \nÄöÿ~',
      'a',
      'ab@`P0\x10@',
    ];
    for (final (tool, encode, decode) in <(String, _Values, _Values)>[
      ('brainfk', {}, {}),
      for (final variant in brainfkVariants.keys)
        ('brainfk', {'variant': variant}, {'variant': variant}),
      for (final custom in ['a\nb\nc\nd\ne\nf\ng\nh'])
        (
          'brainfk',
          {'variant': 'custom', 'custom': custom},
          {'variant': 'custom', 'custom': custom},
        ),
      ('ook', {}, {}),
      ('hohoho', {}, {}),
      ('cow', {}, {}),
      ('whitespace_language', {}, {}),
      ('malbolge', {}, {'strict': true}),
      ('befunge', {}, {'seed': 1}),
      for (final seed in [1, 2, 3]) ('beatnik', {'seed': seed}, {}),
    ]) {
      for (final text in texts) {
        // Nicht jede Sprache kann jedes Zeichen, siehe unten.
        final special = text.contains('°') || text.contains('Ä');
        if (special && ['cow', 'malbolge'].contains(tool)) continue;
        final program = await _generate(tool, text, encode);
        expect(await _run(tool, program, decode), (
          text,
          null,
        ), reason: '$tool $encode');
      }
    }
  });

  test('Befunge: der Weg passt für jede Länge auf die Fläche', () async {
    for (var length = 1; length <= 160; length++) {
      final text = [
        for (var i = 0; i < length; i++)
          String.fromCharCode(33 + (i * 7 + length) % 222),
      ].join();
      final program = await _generate('befunge', text);
      expect(program.split('\n').every((line) => line.length <= 80), isTrue);
      expect(await _run('befunge', program, {'seed': 1}), (text, null));
    }
    expect(await _generate('befunge', 'x' * 161), 'error_befunge_text');
  });

  test('Generatoren lehnen unmögliche Zeichen ab', () async {
    for (final (tool, text) in [
      ('brainfk', '€'),
      ('ook', '€'),
      ('hohoho', '€'),
      ('deadfish', '€'),
      ('cow', 'ä'),
      ('befunge', '€'),
      ('malbolge', '«'),
      ('malbolge', '€'),
    ]) {
      expect(await _generate(tool, text), 'error_program_character');
    }
    // Hier geht jedes Zeichen.
    final program = await _generate('whitespace_language', '€😀');
    expect(await _run('whitespace_language', program), ('€😀', null));
  });

  group('Brainf**k', () {
    test('Beispiele', () async {
      for (final (program, input, output) in [
        ('++++++++++[>++++++++<-]>+++++++.---.--------------.', '', 'WTF'),
        ('nur Text', '', ''),
        (',[.,]', 'ABC123', 'ABC123'),
        (rot13Brainfk, 'ABC123', 'NOP123'),
        // Zellen laufen über, das Band ist ein Ring.
        ('-[>+<-]<+++++[>>.<<-]', '', 'ÿÿÿÿÿ'),
      ]) {
        final values = {'program_input': input};
        expect(await _run('brainfk', program, values), (output, null));
      }
    });

    test('Abbrüche', () async {
      const loop = 'error_program_steps';
      expect(await _run('brainfk', '+[]'), ('', loop));
      expect(await _run('brainfk', '+[.]'), (
        '\x01' * 100001,
        'error_program_output',
      ));
      expect(await _run('brainfk', '[+'), ('', 'error_program_loop_close'));
      expect(await _run('brainfk', '+' * 65 + '.]'), (
        'A',
        'error_program_loop_open',
      ));
    });

    test('Befehle nach der Liste auf esolangs.org', () {
      String brainfk(String variant, String code) =>
          brainfkVariants[variant]!.toBrainfk(code);
      expect(
        brainfk(
          'german',
          'Rechts links\nAddition SUBTRAKTION Ausgabe Eingabe '
              'Schleifenanfang Schleifenende',
        ),
        '><+-.,[]',
      );
      expect(brainfk('ternary', '01 00 11 10 21 20 02 12'), '><+-.,[]');
      expect(brainfk('uwu', 'OwO °w° UwU QwQ @w@ >w< ~w~ ¯w¯'), '><+-.,[]');
      expect(
        brainfk('fluffle_puff', 'b t bf pl ! ? *gasp* *pomf*'),
        '><+-.,[]',
      );
      expect(
        brainfk('screamcode', 'AAAH AAAAGH FUCK SHIT !!!!!! WHAT?! OW OWIE'),
        '><+-.,[]',
      );
      // Umbrüche zwischen den Wörtern eines Befehls; Zeichen wie + und - im
      // übrigen Text zählen nicht.
      expect(
        brainfk('mierda', 'Mas - Iniciar\n Bucle + Terminar Bucle'),
        '+[]',
      );
      // Ohne Leerzeichen mehrdeutig, gelesen wie in der alten App.
      expect(
        brainfk('pikalang', 'pipipipikapipikapipikapikapipichu'),
        '>+,,,-+<',
      );
      expect(brainfk('nagawooski', 'anganawooski'), '.<>+-');
      expect(brainfk('nak', 'Nak. Nak? Nak!\nNak!'), '>-');
    });

    test('Eigene Befehle brauchen acht verschiedene Zeilen', () async {
      for (final custom in ['', 'a\nb', 'a\nb\nc\nd\ne\nf\ng\ng']) {
        final values = {'variant': 'custom', 'custom': custom};
        expect(await _run('brainfk', 'a', values), (
          '',
          'error_brainfk_custom',
        ));
      }
    });
  });

  test('Ook in jeder Schreibweise', () async {
    for (final program in ['Ook. Ook! Ook! Ook.', 'ook.ook!ook!ook.', '.!!.']) {
      expect(await _run('ook', program, {'program_input': 'x'}), ('x', null));
    }
  });

  test('Hohoho', () async {
    expect(
      await _generate('hohoho', '\x01\x01'),
      'Ho! Ho! Hoho! Hohoho! Hoho!',
    );
    const cat = 'Hoho! Ho! Hohohoho! Hoho! Hoho! Hohoho! Ho!';
    expect(await _run('hohoho', cat, {'program_input': 'ABC'}), ('ABC', null));
    expect(await _run('hohoho', 'Ho! Ho!'), ('', 'error_hohoho_program'));
    expect(await _run('hohoho', '++'), ('', 'error_hohoho_program'));
  });

  group('COW', () {
    test('Beispiele', () async {
      final (fibonacci, stopped) = await _run('cow', cowFibonacci);
      expect(fibonacci, startsWith('1\n1\n2\n3\n5\n8\n13\n'));
      expect(stopped, isNotNull);
      expect(await _run('cow', cowHello), ('Hello, World!', null));
      expect(await _run('cow', cowFrank), ('Frank', null));
      expect(await _run('cow', 'Eine Kuh: MoO und OOM!'), ('1\n', null));
    });

    test('Eingaben', () async {
      const program = 'oom OOM moO Moo Moo';
      expect(await _run('cow', program, {'program_input': '-12x'}), (
        '-12\nx',
        null,
      ));
      expect(await _run('cow', program), ('', 'error_program_no_input'));
      expect(await _run('cow', program, {'program_input': 'x'}), (
        '',
        'error_program_invalid_input',
      ));
    });

    test('mOO führt den Befehl aus, auch Sprünge', () async {
      // Der Wert 10 druckt sich selbst.
      expect(await _run('cow', '${'MoO ' * 10}mOO'), ('10\n', null));
      expect(await _run('cow', 'MoO MoO MoO mOO'), (
        '',
        'error_program_command',
      ));
      // Wert 7 (MOO) ist nicht null: weiter mit dem nächsten Befehl.
      expect(await _run('cow', '${'MoO ' * 7}mOO OOM'), ('7\n', null));
      // Wert 0 (moo) springt zurück, dort fehlt ein MOO.
      expect(await _run('cow', 'OOM mOO'), ('0\n', 'error_program_loop_open'));
    });

    test('Speicher', () async {
      expect(await _run('cow', 'mOo'), ('', 'error_program_memory'));
      expect(await _run('cow', '${'moO ' * 300}OOM'), ('0\n', null));
    });
  });

  test('Deadfish', () async {
    expect(await _run('deadfish', 'iisiiiisiiiiiiiio'), ('H', null));
    expect(await _run('deadfish', 'iissso'), ('0', null));
    expect(await _run('deadfish', 'diissisdo'), ('288', null));
    expect(await _run('deadfish', 'Otto'), ('0 0', null));
    expect(
      await _generate('deadfish', 'Hi', {'variant': 'xkcd'}),
      startsWith('xxkk'),
    );
    expect(
      await _run('deadfish', 'xxkxxxxkxxxxxxxxc iso', {'variant': 'xkcd'}),
      ('H', null),
    );
    for (final text in ['Hallo Welt', 'ÿ ä!']) {
      expect(await _run('deadfish', await _generate('deadfish', text)), (
        text,
        null,
      ));
    }
    expect(await _run('deadfish', 'iiisssssssso'), (
      '',
      'error_deadfish_large',
    ));
  });

  group('Whitespace', () {
    /// Programm aus den Buchstaben S, T und L.
    Future<(String, String?)> run(String program, [String input = '']) =>
        _run('whitespace_language', program, {'program_input': input});

    test('Beispiele', () async {
      expect(await run(whitespaceFibonacciwhitespace, '5'), (
        'How many? 1\n1\n2\n3\n5\n8\n13\n',
        null,
      ));
      expect(await run(whitespaceCalc, '5 3 -1'), (
        'Enter some numbers, then -1 to finish\r\n'
            'Number:Number:Number:Total is 8\r\n',
        null,
      ));
    });

    test('Alle Schreibweisen', () async {
      for (final program in [
        '   \t     \t\n\t\n  \n\n\n',
        'SSSTSSSSST LTLSS LLL',
        'LLLTLLLLLT UTULL UUU',
        '[Space][Space][Space][Tab][Space][Space][Space][Space][Space][Tab]'
            '[LF] [Tab][LF][Space][Space] [LF][LF][LF]',
      ]) {
        expect(await run(program), ('A', null), reason: program);
      }
    });

    test('Rechnen mit Vorzeichen, große Zahlen', () async {
      const minus7 = 'ssttttl', two = 'ssstsl', minus2 = 'ssttsl';
      const seven = 'ssstttl', divide = 'tsts', modulo = 'tstt';
      for (final (code, result) in [
        ('$minus7$two$divide', '-4'),
        ('$minus7$two$modulo', '1'),
        ('$seven$minus2$divide', '-4'),
        ('$seven$minus2$modulo', '-1'),
        ('$minus7$minus2$modulo', '-1'),
        (two + 'slstssl' * 6, '18446744073709551616'),
      ]) {
        expect(await run('${code}tlstlll'), (result, null), reason: code);
      }
      expect(await run('${seven}sssl${divide}lll'), (
        '',
        'error_program_division',
      ));
    });

    test('Stapel und Speicher', () async {
      const push = 'ssstlssstslssstttl';
      const print = 'tlst';
      expect(await run('${push}stsssl${print}lll'), ('7', null));
      expect(await run('${push}stsststl${print}lll'), (
        '',
        'error_program_stack',
      ));
      expect(await run('${push}stlsstl$print${print}lll'), ('71', null));
      expect(await run('${push}stlttl$print${print}lll'), (
        '7',
        'error_program_stack',
      ));
      // Nie beschriebener Speicher ist 0.
      expect(await run('${push}ttt${print}lll'), ('0', null));
    });

    test('Abbrüche', () async {
      expect(await run('ssstltlst'), ('1', 'error_program_no_end'));
      expect(await run('lslsl'), ('', 'error_program_position'));
      expect(await run('lsssllslsl'), ('', 'error_program_steps'));
      expect(await run('ssssltltt'), ('', 'error_program_no_input'));
      expect(await run('sssltltt', 'x'), ('', 'error_program_invalid_input'));
      expect(await run('sssttttttttttttttttttttttltlss'), (
        '',
        'error_program_code',
      ));
      expect(await run('0815'), ('', 'error_program_command'));
    });
  });

  group('Malbolge', () {
    test('Beispiele', () async {
      for (final (program, output) in [
        (malbolgeHelloWorld, 'Hello World!'),
        (malbolgeWelcome, 'Welcome'),
        (malbolgeMalbolge, 'Mark mag Malbolge'),
        (malbolgeKoordinaten, 'Der Cache liegt bei N 52 27.345 E 013 09.783'),
      ]) {
        expect(await _run('malbolge', program), (output, null));
      }
    });

    test('Befehlsbuchstaben gelten auch als Programm', () async {
      final output = await runOk('malbolge', {'mode': 'encode', 'input': 'GC'});
      final sections = (output as SectionsOutput).sections;
      final commands = (sections.last.output as TextOutput).value;
      expect(commands, matches(r'^io{98}[op*<]*<v$'));
      expect(await _run('malbolge', commands), ('GC', null));
      // Kein Rest vom vorigen Lauf.
      expect(
        await _generate('malbolge', 'GC'),
        (sections.first.output as TextOutput).value,
      );
    });

    test('Abbrüche', () async {
      expect(await _run('malbolge', 'a'), ('', 'error_malbolge_length'));
      expect(await _run('malbolge', 'Hallo'), ('', 'error_malbolge_program'));
      expect(await _run('malbolge', '/v'), ('', 'error_program_no_input'));
      final steps = await runOk('malbolge', {
        'mode': 'decode',
        'input': 'ov',
        'steps': true,
      });
      final table = (steps as SectionsOutput).sections.last.output;
      expect((table as TableOutput).rows, [
        ['0', 'o', 'nop'],
        ['1', 'v', 'end'],
      ]);
    });
  });

  group('Befunge', () {
    Future<(String, String?)> run(
      String program, {
      String input = '',
      int seed = 1,
    }) => _run('befunge', program, {'program_input': input, 'seed': seed});

    test('Beispiele', () async {
      for (final (program, input, output) in [
        (
          '>              v\nv  ,,,,,"Hello"<\n>48*,          v\n'
              'v,,,,,,"World!"<\n>25*,@',
          '',
          'Hello World!\n',
        ),
        (
          ' >25*"!dlrow ,olleH":v\n                  v:,_@\n'
              '                  >  ^\n',
          '',
          'Hello, world!\n',
        ),
        ('4 3 + . @', '', '7 '),
        ('vv    <>v *<\n&>:1-:|\$>\\:|\n>^    >^@.\$<', '7', '5040 '),
      ]) {
        expect(await run(program, input: input), (output, null));
      }
    });

    test('Ohne Startzahl', () async {
      expect(await _run('befunge', '1.@'), ('1 ', null));
    });

    test('Eingaben der Reihe nach', () async {
      expect(await run('&.&.~,~,@', input: '12 -3 xy'), ('12 -3 xy', null));
      expect(await run('&.&.@', input: '1'), ('1 ', 'error_program_no_input'));
      expect(await run('&.@', input: 'x'), ('', 'error_program_invalid_input'));
    });

    test('Rechnen', () async {
      expect(await run('07-2/.07-2%.72`.27`.0!.@'), ('-3 -1 1 0 1 ', null));
      expect(await run('10/@'), ('', 'error_program_division'));
      expect(await run('10%@'), ('', 'error_program_division'));
    });

    test('Rand der Fläche', () async {
      // Nach links über den Rand; der Sprung überquert ihn ebenso.
      expect(await run('<${' ' * 76}@.1'), ('1 ', null));
      expect(await run('v\n#\n1\n.\n@'), ('0 ', null));
      expect(await run('<${' ' * 74}@.12#'), ('1 ', null));
      expect(await run('#<@.1${' ' * 73}  '), ('', null));
      expect(await run('98*8+0g@'), ('', 'error_program_position'));
      expect(await run('052*52*+52*+g@'), ('', 'error_program_position'));
    });

    test('Zufall kennt alle vier Richtungen', () async {
      // Von der Ecke aus führt jeder Weg zu einer anderen Zahl.
      final program = [
        '?1.@${' ' * 73}@.2',
        '3',
        '.',
        '@',
        for (var i = 4; i < 22; i++) '',
        '@',
        '.',
        '4',
      ].join('\n');
      expect(
        {
          for (var seed = 1; seed <= 60; seed++)
            (await run(program, seed: seed)).$1,
        },
        {'1 ', '2 ', '3 ', '4 '},
      );
    });

    test('Selbst verändertes Programm', () async {
      expect(await run('"A"70p ,@'), ('', 'error_program_command'));
      expect(await run('"@"90p 1.  2.@'), ('1 ', null));
      expect(await run('900 p00g,@'), ('\t', null));
    });

    test('Größe und unbekannte Befehle', () async {
      expect(await run('x' * 81), ('', 'error_befunge_size'));
      expect(await run('>\n' * 26 + '@'), ('', 'error_befunge_size'));
      expect(await run('1.A'), ('1 ', 'error_program_command'));
      expect(await run('>'), ('', 'error_program_steps'));
    });
  });

  group('Beatnik', () {
    test('Beispiele', () async {
      expect(await _run('beatnik', beatnikCliffleCorrect), ('\niH', null));
      expect(await _run('beatnik', beatnikGC2M99K, {'version': 'de'}), (
        'Cache bei:N51°15.176 E6° 32.373',
        null,
      ));
      expect(
        await _run('beatnik', 'Hello, aunts! Around, around, swim!', {
          'program_input': 'A',
        }),
        ('H', null),
      );
      expect(await _run('beatnik', beatnikAlphabet), (
        String.fromCharCodes([for (var i = 32; i < 127; i++) i]),
        null,
      ));
    });

    test('Zahlen als Programm, null darf eine Zahl sein', () async {
      expect(await _run('beatnik', '5 65 9 17'), ('A', null));
      expect(await _run('beatnik', '5 65 9'), ('A', null));
      expect(await _run('beatnik', '5 0 13 1 17 5 65 9'), ('A', null));
      expect(await _run('beatnik', '5 65'), ('', null));
    });

    test('Abbrüche', () async {
      expect(await _run('beatnik', '7'), ('', 'error_program_stack'));
      expect(await _run('beatnik', '5'), ('', 'error_program_position'));
      expect(await _run('beatnik', '8'), ('', 'error_program_no_input'));
      expect(await _run('beatnik', '5 0 15 4'), ('', 'error_program_position'));
    });

    test('Schritte zeigen Wörter und Befehle', () async {
      final output = await runOk('beatnik', {
        'mode': 'decode',
        'input': 'Hello, aunts! Around, around, swim!',
        'program_input': 'A',
        'steps': true,
      });
      final table = (output as SectionsOutput).sections[1].output;
      expect((table as TableOutput).rows, [
        ['Hello', '8', 'input'],
        ['aunts', '5', 'push'],
        ['Around', '7', '↑'],
        ['around', '7', 'add'],
        ['swim', '9', 'output'],
      ]);
    });
  });
}
