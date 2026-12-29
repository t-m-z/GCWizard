// Chef: https://www.dangermouse.net/esoteric/chef.html , dazu Rezepte aus den
// Tests der alten App.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<ToolOutput> cook(String recipe, {String input = '', int seed = 1}) =>
    runOk('chef', {
      'mode': 'decode',
      'input': recipe,
      'program_input': input,
      'seed': seed,
    });

String? section(ToolOutput output, String key) => output is SectionsOutput
    ? output.sections.where((s) => s.labelKey == key).firstOrNull?.output.copy
    : null;

/// Rezept mit Mehl 10, Salz 3, Pfeffer 80 und flüssiger Milch 65.
String recipe(String method) =>
    '''
Test.

Ingredients.
10 g flour
3 g salt
80 g pepper
65 ml milk
sugar

Method.
$method
Pour contents of the mixing bowl into the baking dish.

Serves 1.''';

const helloWorldCake = '''
Hello World Cake with Chocolate sauce.

This prints hello world, while being tastier than Hello World Souffle.

Ingredients.
33 g chocolate chips
100 g butter
54 ml double cream
2 pinches baking powder
114 g sugar
111 ml beaten eggs
119 g flour
32 g cocoa powder
0 g cake mixture

Cooking time: 25 minutes.

Pre-heat oven to 180 degrees Celsius.

Method.
Put chocolate chips into the mixing bowl.
Put butter into the mixing bowl.
Put sugar into the mixing bowl.
Put beaten eggs into the mixing bowl.
Put flour into the mixing bowl.
Put baking powder into the mixing bowl.
Put cocoa  powder into the mixing bowl.
Stir the mixing bowl for 1 minute.
Combine double cream into the mixing bowl.
Stir the mixing bowl for 4 minutes.
Liquefy the contents of the mixing bowl.
Pour contents of the mixing bowl into the baking dish.
bake the cake mixture.
Wait until baked.
Serve with chocolate sauce.

chocolate sauce.

Ingredients.
111 g sugar
108 ml hot water
108 ml heated double cream
101 g dark chocolate
72 g milk chocolate

Method.
Clean the mixing bowl.
Put sugar into the mixing bowl.
Put hot water into the mixing bowl.
Put heated double cream into the mixing bowl.
dissolve the sugar.
agitate the sugar until dissolved.
Liquefy the dark chocolate.
Put dark chocolate into the mixing bowl.
Liquefy the milk chocolate.
Put milk chocolate into the mixing bowl.
Liquefy contents of the mixing bowl.
Pour contents of the mixing bowl into the baking dish.
Refrigerate for 1 hour.''';

void main() {
  group('Anweisungen', () {
    for (final (method, expected) in [
      ('Put flour into mixing bowl. Put the milk into the mixing bowl.', 'A10'),
      (
        'Put flour into mixing bowl. Fold salt into mixing bowl. '
            'Put salt into mixing bowl. Put salt into 1st mixing bowl.',
        '1010',
      ),
      ('Put flour into mixing bowl. Add salt.', '13'),
      ('Put salt into mixing bowl. Remove flour from mixing bowl.', '-7'),
      ('Put flour into mixing bowl. Combine salt into mixing bowl.', '30'),
      ('Put flour into mixing bowl. Divide salt into mixing bowl.', '3'),
      ('Add dry ingredients.', '93'),
      ('Liquefy pepper. Put pepper into mixing bowl.', 'P'),
      (
        'Put salt into mixing bowl. Put flour into mixing bowl. '
            'Put pepper into mixing bowl. Stir for 1 minute.',
        '10803',
      ),
      (
        'Put salt into mixing bowl. Put flour into mixing bowl. '
            'Put pepper into mixing bowl. Stir flour into the mixing bowl.',
        '10380',
      ),
      ('Put salt into mixing bowl. Clean mixing bowl.', ''),
      (
        'Shake the salt. Put salt into mixing bowl. '
            'Stir the salt until shaked.',
        '123',
      ),
      // Innere Schleife mit demselben Verb.
      (
        'Mash the salt. Mash the flour. Put flour into mixing bowl. '
            'Set aside. Wait until mashed. Put salt into mixing bowl. '
            'Mash the salt until mashed.',
        '110210310',
      ),
      // Zweite Schüssel; sie landet nicht in der Form.
      ('Put salt into 2nd mixing bowl. Put flour into mixing bowl.', '10'),
    ]) {
      test(method, () async {
        final output = await cook(recipe(method));
        expect(output.copy ?? section(output, 'program.output'), expected);
      });
    }

    test('Eingabe, auch negativ', () async {
      const method =
          'Take salt from refrigerator. Take flour from refrigerator. '
          'Put salt into mixing bowl. Add flour.';
      expect((await cook(recipe(method), input: '12, -5')).copy, '7');
      final output = await cook(recipe(method), input: '12');
      expect(section(output, 'chef.sentence'), 'take flour from refrigerator');
    });

    test('Mischen hängt nur von der Startzahl ab', () async {
      final method = [
        for (final name in ['flour', 'salt', 'pepper', 'milk'])
          'Put $name into mixing bowl.',
        'Mix the mixing bowl well.',
      ].join(' ');
      final results = {
        for (var seed = 1; seed <= 20; seed++)
          await cook(recipe(method), seed: seed).then((o) => o.copy!),
      };
      expect(results.length, greaterThan(5));
      expect(
        (await cook(recipe(method), seed: 7)).copy,
        (await cook(recipe(method), seed: 7)).copy,
      );
    });

    test('Ausgießen kopiert: spätere Schritte ändern die Form nicht', () async {
      final output = await cook(
        recipe(
          'Put salt into mixing bowl. '
          'Pour contents of the mixing bowl into the 2nd baking dish. '
          'Add flour.',
        ).replaceFirst('Serves 1', 'Serves 2'),
      );
      expect(output.copy, '13\n3');
    });
  });

  group('Laufzeitfehler', () {
    for (final (method, code) in [
      ('Fold salt into mixing bowl.', 'error_chef_bowl_empty'),
      ('Put sugar into mixing bowl.', 'error_chef_no_amount'),
      (
        'Put salt into mixing bowl. Remove salt. Fold salt into mixing bowl. '
            'Put flour into mixing bowl. Divide salt.',
        'error_program_division',
      ),
      ('Serve with rice.', 'error_chef_side_dish'),
      ('Boil the salt. Wait until boiled.', 'error_program_steps'),
      (
        'Put flour into mixing bowl. Boil the salt. Combine flour. '
            'Wait until boiled.',
        'error_chef_too_large',
      ),
    ]) {
      test(code, () async {
        final output = await cook(recipe(method)) as SectionsOutput;
        final table =
            output.sections
                    .firstWhere((s) => s.labelKey == 'program.stopped')
                    .output
                as TableOutput;
        expect(table.rows.single.first, code);
      });
    }
  });

  group('Fehler im Rezept', () {
    for (final (text, code) in [
      ('Test.', 'error_chef_ingredients'),
      ('Test.\n\nIngredients.\n1 g salt', 'error_chef_method'),
      (recipe('').replaceFirst('Serves 1.', ''), 'error_chef_no_serves'),
      (recipe('').replaceFirst('Serves 1.', 'Serves.'), 'error_chef_serves'),
      (recipe('').replaceFirst(' flour', ''), 'error_chef_ingredient'),
      (recipe('Put rice into mixing bowl.'), 'error_chef_unknown'),
      (recipe('Eat everything.'), 'error_chef_step'),
      (recipe('Put salt into 0th mixing bowl.'), 'error_chef_place'),
      (recipe('Sift the salt.'), 'error_chef_loop_open'),
      (recipe('Wait until sifted.'), 'error_chef_loop_end'),
      (recipe('Set aside.'), 'error_chef_set_aside'),
    ]) {
      test(code, () async {
        final error = await runErr('chef', {'mode': 'decode', 'input': text});
        expect(error.code, code);
      });
    }
  });

  group('Ganze Rezepte', () {
    test('Beilage gibt selbst aus und kennt die Form des Kochs', () async {
      expect((await cook(helloWorldCake)).copy, 'Hello world!');
    });

    test('jede Beilage beginnt mit frischen Zutaten', () async {
      final output = await cook('''
Test.
Ingredients.
0 g salt
Method.
Serve with sauce.
Serve with sauce.
Pour contents of the mixing bowl into the baking dish.
Serves 1.

Sauce.
Ingredients.
2 g sugar
Method.
Clean mixing bowl.
Mash the sugar.
Put sugar into mixing bowl.
Mash the sugar until mashed.''');
      expect(output.copy, '1212');
    });

    test('Deutsch, freie Sätze; Zahlen auch als Text', () async {
      final output = await cook('''
Omas Strudel
Zutaten:
72 g Mehl
97 g süße Äpfel
108 g Butter
111 ml Milch

Garzeit:
1 Stunde

Zubereitung:
Milch in die Schüssel geben. Butter in die Schüssel geben und Butter in die Schüssel geben.
Süße Äpfel in die Schüssel geben

Mehl in die Schüssel geben. Schüssel in einen großen Topf stürzen.

Portionen: 1''');
      expect(section(output, 'program.output'), '7297108108o');
      expect(section(output, 'chef.as_text'), 'Hallo');
    });

    test('Köcheln im Topf macht auch die Form flüssig', () async {
      final output = await cook('''
Zutaten:
72 g Mehl
Zubereitung:
Mehl in die Schüssel geben. Schüssel in einen großen Topf stürzen. Schüssel abwaschen und das Ganze im Topf für 30 Minuten schööön köcheln lassen und dann servieren.
Portionen: 1''');
      expect(output.copy, 'H');
    });
  });

  group('Generator', () {
    final many = String.fromCharCodes([for (var i = 33; i < 400; i++) i]);
    for (final text in [
      'Hallo Welt',
      'N 52° 08.123 E 013° 45.678',
      '65A65A 32 007 1009 1000000007 1234567890123',
      'Zeile 1\nZeile 2 – 😀',
      many,
      [for (var i = 100; i < 260; i++) i].join(' '),
    ]) {
      test(text.length > 30 ? '${text.length} Zeichen' : text, () async {
        for (final language in ['de', 'en']) {
          for (final sideDishes in [true, false]) {
            final written = await runOk('chef', {
              'mode': 'encode',
              'input': text,
              'language': language,
              'side_dishes': sideDishes,
              'title': 'Mein Rezept.',
              'comment': 'Schmeckt\n\nimmer.',
              'time': 30,
              'temperature': 180,
            });
            final output = await cook(written.copy!);
            expect(output.copy ?? section(output, 'program.output'), text);
          }
        }
      });
    }

    test('Aufbau', () async {
      final written = await runOk('chef', {
        'mode': 'encode',
        'input': '100',
        'language': 'de',
        'side_dishes': true,
        'time': 5,
      });
      final lines = written.copy!.split('\n');
      expect(lines.first, 'Nouvelle Cuisine.');
      expect(lines, contains('Garzeit: 5 Minuten.'));
      expect(lines.last, endsWith('kombinieren.'));
      expect(written.copy, isNot(contains('Ofen')));
    });
  });
}
