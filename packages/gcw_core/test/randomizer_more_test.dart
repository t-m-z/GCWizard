// Zufallsgeneratoren aus Welle C: Karten, Münze, Farbe, Koordinaten,
// Kommazahlen, Listen, Passwörter, Schere-Stein-Papier, Text.
import 'package:gcw_core/domain/colors/colors.dart';
import 'package:gcw_core/domain/coordinates/geodesy.dart';
import 'package:gcw_core/domain/randomizer/password.dart';
import 'package:gcw_core/domain/randomizer/seeded_random.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/misc/randomizer_cards/run.dart';
import 'package:gcw_core/tools/misc/randomizer_rockpaperscissors/run.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<ToolOutput>> sections(
    String id,
    Map<String, Object?> values,
  ) async => [
    for (final section in (await runOk(id, values) as SectionsOutput).sections)
      section.output,
  ];

  String text(ToolOutput output) => (output as TextOutput).value;
  List<List<String>> rows(ToolOutput output) => (output as TableOutput).rows;

  test('Kommazahl zwischen 0 und 1', () {
    final random = SeededRandom(1);
    var sum = 0.0;
    for (var i = 0; i < 10000; i++) {
      final value = random.nextDouble();
      expect(value, inInclusiveRange(0, 1));
      expect(value, isNot(1));
      sum += value;
    }
    expect(sum / 10000, closeTo(0.5, 0.02));
  });

  group('Karten', () {
    test('Kartenspiele', () {
      for (final (name, count, distinct) in [
        ('cards_32', 32, 32),
        ('cards_52', 52, 52),
        ('cards_110', 110, 53),
      ]) {
        final deck = RandomizerCardsTool.cardDeck(name);
        expect(deck, hasLength(count));
        expect(deck.toSet(), hasLength(distinct));
      }
    });

    test('Züge aus einem Stapel', () async {
      final [cards, remaining] = await sections('randomizer_cards', {
        'count': 5,
        'draws': 3,
        'seed': 7,
      });
      expect(rows(cards), hasLength(15));
      expect(rows(cards).map((row) => row.first).toSet(), {'1', '2', '3'});
      expect(rows(cards).map((row) => '${row[1]}${row[2]}').toSet().length, 15);
      expect(text(remaining), '37');
      // Ein weiterer Zug lässt die früheren, wie sie sind.
      final more = await sections('randomizer_cards', {
        'count': 5,
        'draws': 4,
        'seed': 7,
      });
      expect(rows(more.first).take(15), rows(cards));
    });

    test('leerer Stapel', () async {
      final [cards, remaining] = await sections('randomizer_cards', {
        'deck': 'cards_32',
        'count': 30,
        'draws': 2,
        'seed': 7,
      });
      expect(rows(cards), hasLength(32));
      expect(text(remaining), '0');
    });
  });

  test('Münze: Summen passen zu den Würfen', () async {
    final [counts, tosses] = await sections('randomizer_coin', {
      'count': 1000,
      'seed': 3,
    });
    for (final [side, count] in rows(counts)) {
      expect(
        rows(tosses).where((row) => row[1] == side),
        hasLength(int.parse(count)),
      );
      if (!side.endsWith('edge')) expect(int.parse(count), closeTo(500, 80));
    }
  });

  group('Farbe', () {
    test('Umrechnung', () {
      const orange = RgbColor(255, 128, 0);
      expect(orange.hex, '#FF8000');
      expect(orange.cmyk, '0, 50, 100, 0');
      expect(orange.argb, 0xFFFF8000);
      expect(const RgbColor(0, 0, 0).cmyk, '0, 0, 0, 100');
      expect(const RgbColor(1, 2, 10).hex, '#01020A');
    });

    test('Tool', () async {
      final output = await sections('randomizer_color', {'seed': 5});
      expect((output.first as SceneOutput).display, text(output[1]));
      expect(text(output[1]), matches(r'^#[0-9A-F]{6}$'));
    });
  });

  group('Koordinaten', () {
    List<Coordinate> points(List<ToolOutput> output) => switch (output.first) {
      CoordinateOutput(:final coordinate) => [coordinate],
      CoordinateListOutput(:final coordinates) => coordinates,
      _ => throw StateError('${output.first}'),
    };

    test('zwischen zwei Ecken, auch über den 180. Längengrad', () async {
      final found = points(
        await sections('randomizer_coords', {
          'count': 500,
          'first': '10, 170',
          'format': 'coords_dec',
          'second': '-20, -170',
          'second.format': 'coords_dec',
          'seed': 1,
        }),
      );
      expect(found, hasLength(500));
      for (final point in found) {
        expect(point.latitude, inInclusiveRange(-20, 10));
        expect(point.longitude.abs(), inInclusiveRange(170, 180));
      }
      expect(found.any((p) => p.longitude > 0), isTrue);
      expect(found.any((p) => p.longitude < 0), isTrue);
    });

    test('ganze Erde: jede Fläche gleich oft', () async {
      final found = points(
        await sections('randomizer_coords', {
          'count': 1000,
          'first': '90, -180',
          'format': 'coords_dec',
          'second': '-90, 180',
          'second.format': 'coords_dec',
          'seed': 1,
        }),
      );
      // Zwischen 30° Nord und Süd liegt die halbe Kugel.
      expect(
        found.where((p) => p.latitude.abs() < 30).length,
        closeTo(500, 60),
      );
      expect(found.where((p) => p.longitude < 0).length, closeTo(500, 60));
    });

    test('im Umkreis, ohne zweite Ecke', () async {
      const center = Coordinate(52.5, 13.4);
      final found = points(
        await sections('randomizer_coords', {
          'count': 1000,
          'area': 'circle',
          'first': '52.5, 13.4',
          'format': 'coords_dec',
          'distance': 2.0,
          'unit': 'kilometer',
          'seed': 1,
        }),
      );
      final distances = [
        for (final point in found)
          distanceBearing(center, point, Ellipsoid.wgs84).distance,
      ];
      expect(distances.every((d) => d <= 2000.01), isTrue);
      // Der innere Kreis mit halbem Radius hat ein Viertel der Fläche.
      expect(distances.where((d) => d < 1000).length, closeTo(250, 55));
    });

    test('Fehler', () async {
      expect(
        (await runErr('randomizer_coords', {
          'first': '1, 1',
          'format': 'coords_dec',
          'seed': 1,
        })).fields['field'],
        'second',
      );
      expect(
        (await runErr('randomizer_coords', {
          'area': 'circle',
          'first': '1, 1',
          'format': 'coords_dec',
          'distance': -1.0,
          'seed': 1,
        })).code,
        'error_measures_negative',
      );
    });
  });

  group('Kommazahlen', () {
    test('Grenzen in jeder Reihenfolge, Summe und Durchschnitt', () async {
      final [numbers, sum, average] = await sections('randomizer_double', {
        'count': 100,
        'from': 5.0,
        'to': -5.0,
        'seed': 2,
      });
      final values = text(numbers).split('\n').map(double.parse).toList();
      expect(values, hasLength(100));
      expect(values.every((v) => v >= -5 && v <= 5), isTrue);
      final total = values.reduce((a, b) => a + b);
      expect(double.parse(text(sum)), closeTo(total, 1e-7));
      expect(double.parse(text(average)), closeTo(total / 100, 1e-8));
    });

    test('größte Zahlen laufen nicht über', () async {
      final output = await sections('randomizer_double', {
        'from': -1.7e308,
        'to': 1.7e308,
        'seed': 2,
      });
      expect(double.parse(text(output.single)).isFinite, isTrue);
    });
  });

  group('Listen', () {
    const items = 'a\nb\n\nc\r\nd\ne\nf\ng';
    Future<List<List<String>>> groups(Map<String, Object?> values) async => [
      for (final [_, members] in rows(
        await runOk('randomizer_lists', {'items': items, 'seed': 4, ...values}),
      ))
        members.split(', '),
    ];

    test('mischen und ziehen', () async {
      final shuffled = text(
        await runOk('randomizer_lists', {'items': items, 'seed': 4}),
      ).split('\n');
      expect([...shuffled]..sort(), ['a', 'b', 'c', 'd', 'e', 'f', 'g']);
      expect(
        text(
          await runOk('randomizer_lists', {
            'items': items,
            'action': 'draw',
            'number': 3,
            'seed': 4,
          }),
        ).split('\n'),
        shuffled.take(3),
      );
    });

    test('Gruppen', () async {
      final spread = await groups({'action': 'groups', 'number': 3});
      expect(spread.map((g) => g.length), [3, 2, 2]);
      expect([for (final g in spread) ...g].toSet(), hasLength(7));
      expect(
        (await groups({'action': 'groups', 'number': 3, 'limit': 2}))
            .map((g) => g.length),
        [2, 2, 2],
      );
      expect(
        (await groups({'action': 'group_size', 'number': 3}))
            .map((g) => g.length),
        [3, 3, 1],
      );
      expect(
        await groups({'action': 'group_size', 'number': 3, 'limit': 2}),
        hasLength(2),
      );
    });
  });

  group('Passwörter', () {
    const seed = '000102030405060708090a0b0c0d0e0f';

    test('Zeichen, Länge, Wiederholbarkeit', () async {
      final values = {
        'count': 50,
        'length': 40,
        'special': false,
        'seed': seed,
      };
      final output = await sections('randomizer_password', values);
      final passwords = text(output.first).split('\n');
      expect(passwords.toSet(), hasLength(50));
      expect(passwords.every(RegExp(r'^[A-Za-z0-9]{40}$').hasMatch), isTrue);
      final again = await sections('randomizer_password', values);
      expect(text(again.first), text(output.first));
      final other = await sections('randomizer_password', {
        ...values,
        'seed': seed.replaceFirst('0', '1'),
      });
      expect(text(other.first), isNot(text(output.first)));
    });

    test('alle Zeichen gleich oft, auch doppelt eingegebene', () async {
      final output = await sections('randomizer_password', {
        'count': 10,
        'length': 1000,
        'capitals': false,
        'small': false,
        'digits': false,
        'special_characters': 'xxy😀',
        'seed': seed,
      });
      final runes = text(output.first).replaceAll('\n', '').runes.toList();
      expect(runes, hasLength(10000));
      for (final char in ['x', 'y', '😀']) {
        final count = runes.where((rune) => rune == char.runes.single).length;
        expect(count, closeTo(3333, 200));
      }
    });

    test('Fehler', () async {
      expect(
        (await runErr('randomizer_password', {
          'capitals': false,
          'small': false,
          'digits': false,
          'special': false,
          'seed': seed,
        })).code,
        'error_password_characters',
      );
      for (final short in ['', '123', '${seed}0', 'g$seed'.substring(0, 32)]) {
        expect(
          (await runErr('randomizer_password', {'seed': short})).code,
          'error_seed_long',
        );
      }
      expect(
        (await runErr('randomizer_password', {'seed': 1})).code,
        'error_field_type',
      );
    });

    test('Stärke wie in der alten App', () {
      for (final (password, bits) in [
        ('', 0.0),
        ('012', 9.965784284662089),
        ('A', 4.700439718141093),
        ('AbC', 17.10131915442328),
        ('Ab1', 17.862588931160627),
        ('A 1', 19.70956682499284),
        ('à1', 13.428491035332245),
      ]) {
        expect(passwordEntropy(password), closeTo(bits, 1e-9));
      }
      expect(passwordEntropy('¡'), greaterThan(0));
    });
  });

  group('Schere, Stein, Papier', () {
    test('jedes Zeichen schlägt gleich viele', () {
      const signs = ['rock', 'paper', 'scissors', 'lizard', 'spock'];
      String winner(String left, String right) =>
          RandomizerRockpaperscissorsTool.winner(left, right);
      for (final left in signs) {
        expect(signs.where((s) => winner(left, s) == 'left'), hasLength(2));
        for (final right in signs) {
          expect(winner(left, right) == 'left', winner(right, left) == 'right');
        }
      }
      expect(winner('paper', 'rock'), 'left');
      expect(winner('scissors', 'rock'), 'right');
      expect(winner('spock', 'scissors'), 'left');
    });

    test('Tool', () async {
      final [counts, games] = await sections('randomizer_rockpaperscissors', {
        'count': 300,
        'seed': 1,
      });
      expect(rows(counts).fold(0, (sum, row) => sum + int.parse(row[1])), 300);
      expect({for (final row in rows(games)) row[1]}, hasLength(3));
    });
  });

  group('Text mischen', () {
    test('Zeichen, mit ganzen Emojis', () async {
      final mixed = text(
        await runOk('randomizer_text', {'text': 'ab c😀\nd', 'seed': 6}),
      );
      expect(mixed.runes.toList()..sort(), 'abcd😀'.runes.toList()..sort());
    });

    test('Zeilen', () async {
      final mixed = text(
        await runOk('randomizer_text', {
          'text': 'a b\nc\nd e',
          'scope': 'lines',
          'seed': 6,
        }),
      );
      expect(mixed.split('\n')..sort(), ['a b', 'c', 'd e']);
    });
  });
}
