/// Chef-Rezepte schreiben, die einen Text ausgeben.
library;

import '../../../domain/randomizer/seeded_random.dart';
import 'model.dart';
import 'words.dart';

/// Rezept für den Text in [model]. Welche Zutaten es braucht, bestimmt
/// [random].
String writeChef(ChefModel model, SeededRandom random) {
  final words = chefWords[model.language]!;
  final writer = _Writer(words, random);
  if (model.sideDishes) {
    writer.withSideDishes(model.input);
  } else {
    writer.plain(model.input);
  }
  String line(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final title = line(model.title).replaceFirst(RegExp(r'[.\s]+$'), '');
  return [
    '${title.isEmpty ? 'Nouvelle Cuisine' : title}.',
    if (line(model.comment) case final comment when comment.isNotEmpty) comment,
    [words.ingredients, ...writer.ingredients].join('\n'),
    if (model.time > 0) words.time.replaceFirst('%', '${model.time}'),
    if (model.temperature > 0)
      words.oven.replaceFirst('%', '${model.temperature}'),
    [
      words.method,
      ...writer.steps,
      if (!model.sideDishes) words.liquefy,
      words.pour,
    ].join('\n'),
    words.serves,
    ...writer.sideDishes.values,
  ].join('\n\n');
}

final class _Writer {
  _Writer(this._words, this._random);

  final ChefWords _words;
  final SeededRandom _random;
  final ingredients = <String>[];
  final steps = <String>[];

  /// Rezept der Beilage zu ihrer Zahl.
  final sideDishes = <int, String>{};
  final _sideDishNames = <int, String>{};
  final _used = <String>{};

  /// Zutat zu Wert und Zustand. Derselbe Wert kann fest und flüssig vorkommen.
  final _names = <(int, bool), String>{};

  void plain(String text) {
    for (final code in text.runes.toList().reversed) {
      _put(code, liquid: _random.nextInt(2) == 0, always: true);
    }
  }

  /// Zahlen ab 10 bleiben Zahlen, ab 100 rechnet sie eine Beilage aus.
  void withSideDishes(String text) {
    // Führende Nullen und sehr lange Zahlen gehen nur als Zeichen.
    final parts = RegExp(
      r'(?<!\d)[1-9]\d{1,8}(?!\d)|.',
      dotAll: true,
      unicode: true,
    ).allMatches(text).map((match) => match[0]!).toList().reversed;
    for (final (i, part) in parts.indexed) {
      final number = part.length > 1 ? int.tryParse(part) : null;
      if (number == null) {
        _put(part.runes.first, liquid: true);
      } else if (number < 100) {
        _put(number, liquid: false);
      } else {
        // Die Beilage bekommt eine Kopie der Schüssel; darum erst leeren.
        if (i > 0) steps.addAll([_words.pour, _words.clean]);
        steps.add(_words.serveWith.replaceFirst('%', _sideDish(number)));
      }
    }
  }

  /// Gibt eine Zutat mit der Menge [value] in die Schüssel. Mit [always] ist
  /// der Zustand egal, weil am Ende alles flüssig wird.
  void _put(int value, {required bool liquid, bool always = false}) {
    final name = _names.putIfAbsent((value, !always && liquid), () {
      final name = _pick(liquid ? _words.liquid : _words.dry, _used);
      ingredients.add('$value ${_measure(liquid)} $name');
      return name;
    });
    steps.add(_words.put.replaceFirst('%', name));
  }

  String _measure(bool liquid) {
    final measures = liquid ? _words.liquidMeasures : _words.dryMeasures;
    return measures[_random.nextInt(measures.length)];
  }

  /// Ein Wort aus [from], das noch nicht in [used] steht. Sind alle vergeben,
  /// bekommt es eine Nummer.
  String _pick(List<String> from, Set<String> used) {
    for (var number = 1; ; number++) {
      final free = [
        for (final word in from)
          if (number == 1 ? word : '$word $number' case final name
              when !used.contains(name))
            name,
      ];
      if (free.isEmpty) continue;
      final name = free[_random.nextInt(free.length)];
      used.add(name);
      return name;
    }
  }

  String _sideDish(int number) => _sideDishNames.putIfAbsent(number, () {
    var name = '';
    do {
      name = _words.sideDish
          .map((parts) => parts[_random.nextInt(parts.length)])
          .join();
      if (_sideDishNames.length >= 100) {
        name = '$name ${_sideDishNames.length}';
      }
    } while (_sideDishNames.containsValue(name));
    final factor = _factor(number);
    final first = factor ?? number * 2 ~/ 5;
    final second = factor == null ? number - first : number ~/ factor;
    final used = <String>{};
    final one = _pick(_words.dry, used), two = _pick(_words.dry, used);
    sideDishes[number] = [
      '$name.',
      '',
      _words.ingredients,
      '$first ${_measure(false)} $one',
      '$second ${_measure(false)} $two',
      '',
      _words.method,
      _words.put.replaceFirst('%', one),
      (factor == null ? _words.add : _words.combine).replaceFirst('%', two),
    ].join('\n');
    return name;
  });

  /// Größter Teiler von [number] bis zur Wurzel; `null` bei Primzahlen.
  static int? _factor(int number) {
    int? factor;
    for (var i = 2; i * i <= number; i++) {
      if (number % i == 0) factor = i;
    }
    return factor;
  }
}
