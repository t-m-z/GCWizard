// RSA, die Knacker für Vigenère und einfache Ersetzung, Robot Karol.
// Erwartete Werte: https://de.wikipedia.org/wiki/RSA-Kryptosystem,
// Tests der alten App und selbst verschlüsselte Texte.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Abschnitt mit diesem Schlüssel.
ToolOutput section(ToolOutput output, String key) => (output as SectionsOutput)
    .sections
    .firstWhere((s) => s.labelKey == key)
    .output;

String text(ToolOutput output, String key) =>
    (section(output, key) as TextOutput).value;

bool has(ToolOutput output, String key) =>
    (output as SectionsOutput).sections.any((s) => s.labelKey == key);

/// Bild als Zeilen: `#` für jedes belegte Feld, ohne Rand.
List<String> picture(ToolOutput output) {
  final scene =
      (section(output, 'karol_robot.picture') as SceneOutput).scenes.single;
  final width = scene.width.toInt() - 4, height = scene.height.toInt() - 4;
  final rows = List.generate(height, (_) => List.filled(width, '.'));
  for (final shape in scene.shapes.skip(1).cast<PainterPolygon>()) {
    final (x, y) = shape.points.first;
    for (var i = x.toInt(); i < shape.points[1].$1; i++) {
      rows[y.toInt() - 2][i - 2] = '#';
    }
  }
  return [for (final row in rows) row.join()];
}

void main() {
  group('RSA', () {
    const wikipedia = {'prime_p': '307', 'prime_q': '859'};

    test('verschlüsselt jedes Zeichen und nennt d, N und φ', () async {
      final output = await runOk('rsa_rsa', {
        ...wikipedia,
        'mode': 'encode',
        'input': 'WIKIPEDIA IST 42!',
        'public_key': '1721',
      });
      final numbers = text(output, 'rsa_rsa.characters_encrypted');
      expect(
        numbers,
        startsWith('35225 253912 163314 253912 251016 133372 139634 253912'),
      );
      expect(has(output, 'rsa_rsa.numbers_encrypted'), isFalse);
      expect(has(output, 'rsa_rsa.too_large'), isFalse);
      expect((section(output, 'rsa.parameters') as TableOutput).rows, [
        ['rsa.private_key', '1373'],
        ['rsa.n', '263713'],
        ['rsa.phi', '262548'],
      ]);

      final back = await runOk('rsa_rsa', {
        ...wikipedia,
        'mode': 'decode',
        'input': numbers.replaceAll(' ', ', '),
        'private_key': '1373',
      });
      expect(text(back, 'rsa_rsa.characters_decrypted'), 'WIKIPEDIA IST 42!');
    });

    test('ganze Zahlen; Werte ab N sind nicht umkehrbar', () async {
      const primes = {'prime_p': '71', 'prime_q': '83'};
      final output = await runOk('rsa_rsa', {
        ...primes,
        'mode': 'encode',
        'input': '1921 5894',
        'public_key': '17',
      });
      expect(text(output, 'rsa_rsa.numbers_encrypted'), startsWith('1172 '));
      expect(text(output, 'rsa_rsa.too_large'), '5894');
      final back = await runOk('rsa_rsa', {
        ...primes,
        'mode': 'decode',
        'input': '1172',
        'private_key': '1013',
      });
      expect(text(back, 'rsa_rsa.numbers_decrypted'), '1921');
    });

    test('Zahlen über dem letzten Zeichen haben keinen Text', () async {
      final output = await runOk('rsa_rsa', {
        'mode': 'decode',
        'input': '2',
        'private_key': '65537',
        'prime_p': '1000003',
        'prime_q': '1000033',
      });
      expect(has(output, 'rsa_rsa.characters_decrypted'), isFalse);
    });

    test('einzelne Werte, auch mit großen Primzahlen', () async {
      const large = {
        'prime_p': '170141183460469231731687303715884105727', // 2^127 - 1
        'prime_q': '2305843009213693951', // 2^61 - 1
      };
      final p = BigInt.parse(large['prime_p']!);
      final q = BigInt.parse(large['prime_q']!);
      final phi = (p - BigInt.one) * (q - BigInt.one);
      expect((await runOk('rsa_n_calculator', large)).copy, '${p * q}');
      expect((await runOk('rsa_phi_calculator', large)).copy, '$phi');
      final d = await runOk('rsa_d_calculator', {
        ...large,
        'public_key': '65537',
      });
      expect(BigInt.parse(d.copy!) * BigInt.from(65537) % phi, BigInt.one);
    });

    test('Prüfung von e und d', () async {
      for (final (tool, field, good, other) in [
        ('rsa_e_checker', 'public_key', '1721', '1373'),
        ('rsa_d_checker', 'private_key', '1373', '1721'),
      ]) {
        final fits = await runOk(tool, {...wikipedia, field: good});
        expect(
          (section(fits, '$tool.result') as TableOutput).rows.single.single,
          '$tool.valid',
        );
        expect((fits as SectionsOutput).sections.last.output.copy, other);
        final not = await runOk(tool, {...wikipedia, field: '2'});
        expect(
          (section(not, '$tool.result') as TableOutput).rows.single.single,
          '$tool.invalid',
        );
      }
    });

    test('p und q aus N', () async {
      for (final (n, p, q) in [
        ('263713', '307', '859'),
        ('1000036000099', '1000003', '1000033'),
        // Zwei Primzahlen mit je neun Stellen.
        ('1000000016000000063', '1000000007', '1000000009'),
      ]) {
        final output = await runOk('rsa_primes_calculator', {'n': n});
        expect(text(output, 'rsa.prime_p'), p);
        expect(text(output, 'rsa.prime_q'), q);
      }
      for (final (n, factors) in [
        ('49', '7 7'),
        ('30', '2 3 5'),
        ('97', '97'),
        // Quadrat einer Primzahl über 1000 und eine Carmichael-Zahl.
        ('1018081', '1009 1009'),
        ('561', '3 11 17'),
      ]) {
        final output = await runOk('rsa_primes_calculator', {'n': n});
        expect(text(output, 'rsa_primes_calculator.factors'), factors);
      }
    });

    test('Fehler am Feld', () async {
      for (final (values, field, code) in [
        ({'prime_p': '15', 'prime_q': '7'}, 'prime_p', 'error_rsa_not_prime'),
        ({'prime_p': '7', 'prime_q': '7'}, 'prime_q', 'error_rsa_same'),
        ({'prime_p': 'x', 'prime_q': '7'}, 'prime_p', 'error_rsa_number'),
      ]) {
        final error = await runErr('rsa_n_calculator', values);
        expect(error.code, code);
        expect(error.fields['field'], field);
      }
      final error = await runErr('rsa_d_calculator', {
        'prime_p': '5',
        'prime_q': '7',
        'public_key': '3',
      });
      expect(error.code, 'error_rsa_not_coprime');
      final small = await runErr('rsa_primes_calculator', {'n': '1'});
      expect(small.code, 'error_rsa_primes_too_small');
    });
  });

  group('Vigenère-Knacker', () {
    for (final (variant, language, key, cipher, plain) in [
      (
        'repeat',
        'en',
        'HELLO',
        'Altd hlbe tg lrncmwxpo kpxs evl ztrsuicp qptspf. Ivplyprr th pw clhoic pozc. :-)',
        'This text is encrypted with the vigenere cipher. Breaking it is rather easy. :-)',
      ),
      (
        'repeat',
        'de',
        'QUARK',
        'aorqohpeicsblloimecdultvhj',
        'kurzerverschluesseltertext',
      ),
      (
        'repeat',
        'de',
        'BLAISE',
        'Els eave xomypjnh, ewmm oez Sphzrqllnfs zwgie pmjjpcmifx jdt.',
        'Das wird moeglich, weil der Algorithmus recht performant ist.',
      ),
      (
        'repeat',
        'de',
        'BLAISE',
        'elseavexomypjnhewmmoezsphzrqllnfszwgiepmjjpcmifxjdt',
        'daswirdmoeglichweilderalgorithmusrechtperformantist',
      ),
      (
        'autokey',
        'en',
        'HELLO',
        'Altd hxeb al ikvzqtggu uxml wdm opzlrzzk gvtyit. Jglebjek id qf ximpwi etzc. :-)',
        'This text is encrypted with the vigenere cipher. Breaking it is rather easy. :-)',
      ),
      (
        'autokey',
        'de',
        'TEST',
        'Wmwl lax wqf Mifg nq aby Qqbwguemgzdypmfk xcg jqu Uuimlvv ze xvrnxr',
        'Dies ist ein Text um die Entschluesselung mit dem Breaker zu testen',
      ),
      (
        'repeat_all',
        'fr',
        'GCWIZARD',
        'Rg oéotdijevf vvz qv lflykn puz iqjahskh à csiclygn ka wkedvhqlh fq féfsuuebhoeqkoavs gdx oisecoova oolu takgeifngn nu gouoqluchx zmr « icypds » qq cej « céncrfngo », ggpo cimhxu mmdirovo à kugxazr ch okvce. Apa féffgedm tpsosqm ejw ekvrtzwaéa c’lq rabht fuppmmaew épimcyh gp qéjlyvwvs, fuolzdnrqz qv rvjoupzd uhy rqrikhy ab prulqea ue uw xkujlkwna « wxéowqs », céméidrgimmt gku jhbvouvo raev xwtdui. Gj 2013, ltts gk zmtx ponhqnnj jg oéotdijaa, fqz ébé iévgnbnrzéku lznj 222 oapv uqz lvv feneéihtvo rikhy sma trsoqvzukdotaa cfqycyzés à ea kozvot.',
        'Le géocaching est un loisir qui consiste à utiliser la technique du géopositionnement par satellite pour rechercher ou dissimuler des « caches » ou des « géocaches », dans divers endroits à travers le monde. Une géocache typique est constituée d’un petit contenant étanche et résistant, comprenant un registre des visites et parfois un ou plusieurs « trésors », généralement des bibelots sans valeur. En 2013, plus de deux millions de géocaches, ont été répertoriées dans 222 pays sur les différents sites web communautaires consacrés à ce loisir.',
      ),
    ]) {
      test('$variant $language $key (${plain.length} Zeichen)', () async {
        final output = await runOk('vigenerebreaker', {
          'input': cipher,
          'variant': variant,
          'language': language,
        });
        expect(text(output, 'vigenerebreaker.key'), key);
        expect(text(output, 'vigenerebreaker.text'), plain);
      });
    }

    test('ein wiederholter Schlüssel wird gekürzt', () async {
      const plain =
          'Der Schatz liegt unter der alten Eiche am Ufer des kleinen Sees, '
          'wo wir im letzten Sommer gemeinsam gesessen und gelesen haben.';
      final cipher = await runOk('vigenere', {
        'mode': 'encode',
        'input': plain,
        'key': 'WALD',
      });
      final output = await runOk('vigenerebreaker', {
        'input': cipher.copy!,
        'key_length_min': 8,
        'key_length_max': 8,
      });
      expect(text(output, 'vigenerebreaker.key'), 'WALD');
      expect(text(output, 'vigenerebreaker.text'), plain);
    });

    test('Fehler', () async {
      expect(
        (await runErr('vigenerebreaker', {'input': 'ab'})).code,
        'error_vigenerebreaker_short',
      );
      expect(
        (await runErr('vigenerebreaker', {
          'input': 'abcdefg',
          'key_length_min': 5,
          'key_length_max': 4,
        })).code,
        'error_vigenerebreaker_order',
      );
    });
  });

  group('Ersetzungs-Knacker', () {
    const german =
        'Der Schatz liegt unter der alten Eiche am Ufer des kleinen Sees, '
        'wo wir im letzten Sommer gemeinsam gesessen und gelesen haben. '
        'Grabe nicht zu tief, sonst findest du nur Wasser und Steine.';
    const english =
        'The treasure is hidden under the old oak tree near the river, where '
        'we used to sit and read last summer. Do not dig too deep, or you '
        'will find nothing but water and stones. The key of the box is behind '
        'the small church, where the monks kept the milk, the bread and the '
        'books of the village.';
    const russian =
        'Однажды весною, в час небывало жаркого заката, в Москве, на '
        'Патриарших прудах, появились два гражданина. Первый из них был '
        'маленького роста, упитан и лыс, а шляпу свою нёс в руке.';
    for (final (language, plain, letters) in [
      ('de', german, 'abcdefghijklmnopqrstuvwxyz'),
      ('en', english, 'abcdefghijklmnopqrstuvwxyz'),
      ('ru', russian, 'абвгдежзиклмнопрстуфхцчшэюя'),
    ]) {
      test(language, () async {
        // Feste Ersetzung: jeder Buchstabe sieben Stellen weiter, rückwärts.
        String swap(String char) {
          final lower = char.toLowerCase();
          final at = letters.indexOf(lower);
          if (at < 0) return char;
          final to = letters[(letters.length + 7 - at) % letters.length];
          return char == lower ? to : to.toUpperCase();
        }

        final output = await runOk('substitutionbreaker', {
          'input': plain.split('').map(swap).join(),
          'language': language,
        }, assets: libAssets);
        expect(text(output, 'substitutionbreaker.text'), plain);
      });
    }

    test('nennt Alphabet und Regeln, Ungenutztes bleibt offen', () async {
      final output = await runOk('substitutionbreaker', {
        'input': 'xyyxz',
      }, assets: libAssets);
      final [plain, cipher] = text(
        output,
        'substitutionbreaker.key',
      ).split('\n');
      expect(plain, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
      expect(cipher.replaceAll('?', '').split('')..sort(), ['X', 'Y', 'Z']);
      final rules = text(output, 'substitutionbreaker.rules').split('\n');
      final to = {
        for (final r in rules) r[0].toLowerCase(): r[2].toLowerCase(),
      };
      expect(
        'xyyxz'.split('').map((c) => to[c]).join(),
        text(output, 'substitutionbreaker.text'),
      );
    });

    test('Fehler', () async {
      expect(
        (await runErr('substitutionbreaker', {
          'input': 'abc',
        }, assets: libAssets)).code,
        'error_substitutionbreaker_short',
      );
      expect(
        (await runErr('substitutionbreaker', {'input': 'abcd'})).code,
        'error_substitutionbreaker_asset',
      );
    });
  });

  group('Robot Karol', () {
    Future<ToolOutput> run(String program) =>
        runOk('karol_robot', {'mode': 'decode', 'input': program});

    test('schreibt in jeder Sprache dasselbe Bild', () async {
      for (final language in ['de', 'en', 'fr']) {
        final output = await runOk('karol_robot', {
          'mode': 'encode',
          'input': 'Hi 1\n.',
          'language': language,
        });
        expect(picture(output), [
          '#...#..###...........#',
          '#...#...#...........##',
          '#...#...#..........#.#',
          '#####...#............#',
          '#...#...#............#',
          '#...#...#............#',
          '#...#..###...........#',
          '......................',
          '......................',
          '......................',
          '......................',
          '......................',
          '......................',
          '......................',
          '......................',
          '#.....................',
        ]);
        final back = await run(text(output, 'karol_robot.program'));
        expect(picture(back), picture(output));
        expect(has(back, 'karol_robot.unknown'), isFalse);
      }
    });

    test('Zeilen, Klammern, Leerzeichen und Farben', () async {
      final output = await run(
        'Hinlegen(blau)\nLinksDrehen\n\nhinlegen ( hell rot )  '
        'Schritt (2)\tMarkeSetzen Hinlegen(foncé) hinlegen(rouge foncé)',
      );
      final scene =
          (section(output, 'karol_robot.picture') as SceneOutput).scenes.single;
      expect(scene.shapes.skip(1).map((s) => s.color), [
        0xFFFF5252, // rechts vom Start
        0xFFFFFF00, // Marke
        0xFFB71C1C, // vor Karol
        0xFF2196F3, // unter dem Start
      ]);
      expect(picture(output), ['.###', '#...']);
    });

    test('geht auch über den Rand nach oben und links', () async {
      final output = await run(
        'MarkeSetzen RechtsDrehen Schritt MarkeSetzen RechtsDrehen Schritt '
        'MarkeSetzen',
      );
      expect(picture(output), ['#.', '##']);
    });

    test('nimmt auf und beendet', () async {
      final output = await run(
        'markesetzen schritt markesetzen markelöschen hinlegen aufheben '
        'beenden markesetzen',
      );
      expect(picture(output), ['#']);
    });

    test('nennt unbekannte Befehle', () async {
      final output = await run('hüpfen markesetzen warten(500) hüpfen');
      expect(text(output, 'karol_robot.unknown'), 'hüpfen');
    });

    test('Fehler', () async {
      expect(
        (await runErr('karol_robot', {'mode': 'encode', 'input': 'AÄ'})).code,
        'error_karol_robot_character',
      );
      for (final (program, code) in [
        ('schritt', 'error_karol_robot_empty'),
        (
          'hinlegen schritt(99999999999999999999) schritt(5000) hinlegen',
          'error_karol_robot_size',
        ),
      ]) {
        final error = await runErr('karol_robot', {
          'mode': 'decode',
          'input': program,
        });
        expect(error.code, code);
      }
    });
  });
}
