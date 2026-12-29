/// Chef-Rezepte lesen, englisch oder deutsch.
///
/// Sprache: https://www.dangermouse.net/esoteric/chef.html . Die deutschen
/// Sätze stammen aus der alten App; einige davon kommen aus Geocaches und von
/// kryptografie.de. Leerzeilen zwischen den Abschnitten dürfen fehlen.
library;

import '../../../domain/text/text.dart';

enum ChefAction {
  take,
  put,
  fold,
  add,
  remove,
  combine,
  divide,
  addDry,
  liquefy,
  liquefyBowl,

  /// Im Topf köcheln: Schüssel und Form werden flüssig (kryptografie.de).
  simmer,
  stir,
  stirInto,
  mix,
  clean,
  pour,
  loop,
  loopEnd,
  setAside,
  serveWith,
  refrigerate,
  remark,
}

/// Eine Anweisung. Schüsseln und Formen zählen ab 0.
final class ChefStep {
  ChefStep(
    this.action,
    this.sentence, {
    this.ingredient,
    this.bowl = 0,
    this.dish = 0,
    this.number,
    this.name,
  });

  final ChefAction action;
  final String sentence;
  final String? ingredient;
  final int bowl, dish;

  /// Minuten beim Rühren, Stunden beim Kühlen.
  final int? number;

  /// Verb einer Schleife oder Name der Beilage.
  final String? name;

  /// Bei [ChefAction.loop] ihr Ende, bei [ChefAction.loopEnd] ihr Anfang, bei
  /// [ChefAction.setAside] das Ende der innersten Schleife.
  int jump = 0;
}

/// Eine Zutat, wie sie in der Liste steht. Ohne Menge ist [amount] `null`.
typedef ChefIngredient = ({BigInt? amount, bool liquid});

typedef ChefRecipe = ({
  Map<String, ChefIngredient> ingredients,
  List<ChefStep> steps,

  /// So viele Formen kommen auf den Tisch; `null` ohne Angabe.
  int? serves,
});

/// Das Rezept lässt sich nicht lesen. [line] ist die Stelle.
final class ChefSyntaxError implements Exception {
  const ChefSyntaxError(this.code, [this.line = '']);

  final String code;
  final String line;
}

/// Hauptrezept und Beilagen nach ihrem Namen.
typedef ChefBook = ({ChefRecipe main, Map<String, ChefRecipe> sideDishes});

final _ingredientsHeader = RegExp(r'^(ingredients|zutaten)\s*[.:]?$');
final _methodHeader = RegExp(r'^(methods?|zubereitung)\s*([.:]|$)\s*');
final _serves = RegExp(r'^(?:serves|portionen)\s*:?\s*(\d*)\s*\.?$');

/// Zwischen Zutaten und Zubereitung; ohne Bedeutung für das Ergebnis.
final _ignored = RegExp(
  r'^(cooking time|garzeit|kochzeit|pre-? ?heat|oven|ofen|backofen)',
);

ChefBook readChef(String program) {
  final lines = [
    for (final line in program.split(RegExp(r'\r\n|\r|\n')))
      normalizeUmlauts(line.toLowerCase())
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
  ];
  final starts = [
    for (final (i, line) in lines.indexed)
      if (_ingredientsHeader.hasMatch(line)) i,
  ];
  if (starts.isEmpty) throw const ChefSyntaxError('error_chef_ingredients');

  final served = _serveWith(lines);
  final sideDishes = <String, ChefRecipe>{};
  ChefRecipe? main;
  // Titel der Beilage, deren Rezept als Nächstes kommt.
  var title = '';
  for (final (n, start) in starts.indexed) {
    final last = n == starts.length - 1;
    final next = last ? lines.length : starts[n + 1];
    final (recipe, end) = _recipe(lines, start, next, served, last: last);
    if (main == null) {
      main = recipe;
      // Ein Rezept darf sich auch selbst als Beilage reichen.
      final first = lines.take(start).where((l) => l.isNotEmpty).firstOrNull;
      if (first != null) sideDishes[_name(first)] = recipe;
    } else {
      sideDishes[title] = recipe;
    }
    title = _name(
      lines.sublist(end, next).where((l) => l.isNotEmpty).firstOrNull ?? '',
    );
  }
  return (main: main!, sideDishes: sideDishes);
}

/// Name einer Beilage ohne Punkt und Artikel.
String _name(String title) => title.replaceFirst(RegExp(r'\s*[.:]$'), '');

/// Alle Beilagen, die ein Satz irgendwo verlangt.
Set<String> _serveWith(List<String> lines) => {
  for (final sentence in lines.join(' ').split('.'))
    for (final (action, pattern) in [..._english, ..._german])
      if (action == ChefAction.serveWith)
        ?pattern.firstMatch(sentence.trim())?.namedGroup('name'),
};

/// Liest das Rezept, dessen Zutaten in Zeile [start] beginnen. Vor Zeile
/// [next] beginnt das nächste. Liefert auch die Zeile dahinter.
(ChefRecipe, int) _recipe(
  List<String> lines,
  int start,
  int next,
  Set<String> served, {
  required bool last,
}) {
  final ingredients = <String, ChefIngredient>{};
  var i = start + 1;
  for (; i < next && !_methodHeader.hasMatch(lines[i]); i++) {
    if (_ignored.hasMatch(lines[i])) {
      // Alles bis zur Zubereitung überspringen.
      while (i < next && !_methodHeader.hasMatch(lines[i])) {
        i++;
      }
      break;
    }
    if (lines[i].isEmpty) continue;
    final (name, ingredient) = _ingredient(lines[i]);
    ingredients[name] = ingredient;
  }
  if (i == next) throw const ChefSyntaxError('error_chef_method');

  final method = StringBuffer(lines[i].replaceFirst(_methodHeader, ''));
  int? serves;
  for (i++; i < next; i++) {
    final line = lines[i];
    if (_serves.firstMatch(line) case final match?) {
      serves = int.tryParse(match[1]!);
      if (serves == null) throw ChefSyntaxError('error_chef_serves', line);
      i++;
      break;
    }
    // Ohne „Serves“ endet das Rezept vor dem Titel des nächsten.
    if (!last && lines[i - 1].isEmpty && served.contains(_name(line))) break;
    // Ein Absatz trennt Sätze auch ohne Punkt.
    method.write(line.isEmpty ? '. ' : ' $line');
  }
  final german = lines[start].startsWith('zutaten');
  return (
    (
      ingredients: ingredients,
      steps: _steps('$method', ingredients, german: german),
      serves: serves,
    ),
    i,
  );
}

final _amount = RegExp(r'^(\d+) ?(.*)$');
final _measureType = RegExp(r'^(heaped|level|gestrichene?|gehaeufte?) ');
final _dryMeasure = RegExp(r'^(gr?|kg|pinch(es)?|prisen?)( |$)');
final _liquidMeasure = RegExp(
  r'^(ml|l|dash(es)?|drops?|spritzer|tropfen)( |$)',
);
final _measure = RegExp(
  r'^(cups?|tassen?|(tea|table)spoons?|(tee|ess)loeffel)( |$)',
);

(String, ChefIngredient) _ingredient(String line) {
  var name = line.replaceFirst(RegExp(r'\s*\.$'), '');
  BigInt? amount;
  var liquid = false;
  if (_amount.firstMatch(name) case final match?) {
    amount = BigInt.parse(match[1]!);
    name = match[2]!;
    final type = _measureType.hasMatch(name);
    name = name.replaceFirst(_measureType, '');
    liquid = !type && _liquidMeasure.hasMatch(name);
    for (final measure in [_dryMeasure, _liquidMeasure, _measure]) {
      if (measure.hasMatch(name)) {
        name = name.replaceFirst(measure, '');
        break;
      }
    }
  }
  if (name.isEmpty) throw ChefSyntaxError('error_chef_ingredient', line);
  return (name, (amount: amount, liquid: liquid));
}

const _bowl = r'(?:(?<bowl>\d+)(?:st|nd|rd|th) )?mixing bowl';
const _the = '(?:the )?';
const _it = '(?<ingredient>.+?)';

final _english = [
  (ChefAction.take, '^take $_the$_it from ${_the}refrigerator\$'),
  (ChefAction.put, '^put $_the$_it into $_the$_bowl\$'),
  (ChefAction.fold, '^fold $_the$_it into $_the$_bowl\$'),
  (ChefAction.addDry, '^add ${_the}dry ingredients(?: to $_the$_bowl)?\$'),
  (ChefAction.add, '^add $_the$_it(?: (?:to|into|from) $_the$_bowl)?\$'),
  (ChefAction.remove, '^remove $_the$_it(?: (?:to|into|from) $_the$_bowl)?\$'),
  (
    ChefAction.combine,
    '^combine $_the$_it(?: (?:to|into|from) $_the$_bowl)?\$',
  ),
  (ChefAction.divide, '^divide $_the$_it(?: (?:to|into|from) $_the$_bowl)?\$'),
  (ChefAction.liquefyBowl, '^liqu[ie]fy ${_the}contents of $_the$_bowl\$'),
  (ChefAction.liquefy, '^liqu[ie]fy $_the$_it\$'),
  (ChefAction.stir, '^stir (?:$_the$_bowl )?for (?<number>\\d+) minutes?\$'),
  (ChefAction.stirInto, '^stir $_the$_it into $_the$_bowl\$'),
  (ChefAction.mix, '^mix(?: $_the$_bowl)?(?: well)?\$'),
  (ChefAction.clean, '^clean $_the$_bowl(?: well)?\$'),
  (
    ChefAction.pour,
    '^pour ${_the}contents of $_the$_bowl into $_the'
        r'(?:(?<dish>\d+)(?:st|nd|rd|th) )?baking dish$',
  ),
  (ChefAction.setAside, r'^set aside$'),
  (ChefAction.refrigerate, r'^refrigerate(?: for (?<number>\d+) hours?)?$'),
  (ChefAction.serveWith, '^serve with $_the(?<name>.+)\$'),
  (ChefAction.remark, '^suggestion:'),
  (ChefAction.loopEnd, '^\\S+(?: $_the$_it)? until (?<name>\\S+)\$'),
  (ChefAction.loop, '^(?<name>\\S+) $_the$_it\$'),
].map(_compile).toList();

const _der = '(?:den |die |das |der )?';
const _schuessel = r'(?:(?<bowl>\d+)\.?(?:ten?)? )?(?:ruehr)?schuessel';

final _german = [
  (ChefAction.take, '^$_der$_it aus (?:dem )?kuehlschrank nehmen\$'),
  (ChefAction.put, '^$_der$_it in (?:die )?$_schuessel geben\$'),
  (ChefAction.fold, '^$_der$_it(?: in (?:die )?$_schuessel)? unterheben\$'),
  (
    ChefAction.addDry,
    '^alle festen zutaten(?: (?:zu |zur )?(?:der )?$_schuessel)? '
        r'(?:hinzugeben|dazugeben|hinzufuegen)$',
  ),
  for (final (action, verbs) in [
    (ChefAction.add, 'dazugeben|hinzufuegen'),
    (ChefAction.remove, 'abschoepfen|entfernen'),
    (ChefAction.combine, 'kombinieren'),
    (ChefAction.divide, 'teilen'),
  ])
    (
      action,
      '^$_der$_it(?: (?:zur?|mit|aus|in|durch) (?:der |die )?$_schuessel)? '
          '(?:$verbs)\$',
    ),
  (
    ChefAction.liquefyBowl,
    '^inhalte? der $_schuessel(?: auf dem stoevchen)? '
        r'(?:erhitzen|zerlassen|schmelzen|verfluessigen|koecheln)$',
  ),
  (
    ChefAction.liquefy,
    '^$_der$_it (?:erhitzen|zerlassen|schmelzen|verfluessigen)\$',
  ),
  (
    ChefAction.stir,
    '^(?:(?:die )?$_schuessel )?fuer (?<number>\\d+) minuten? umruehren\$',
  ),
  (
    ChefAction.stirInto,
    '^$_der$_it(?: in (?:die )?$_schuessel)? unterruehren\$',
  ),
  (ChefAction.mix, '^inhalt der $_schuessel gut verruehren\$'),
  (ChefAction.clean, '^(?:die )?$_schuessel (?:abwaschen|saeubern)\$'),
  (
    ChefAction.pour,
    '^(?:inhalte? (?:der )?)?$_schuessel (?:auf|in)(?: die| das| den| einen?)? '
        r'(?:(?<dish>\d+)\.?(?:ten?)? )?(?:grossen )?'
        '(?:servier(?:schale|platte)|teller|backblech|topf) '
        r'(?:giessen|stuerzen|schuetten|heben)$',
  ),
  (ChefAction.setAside, '^(?:zur seite stellen|stelle beiseite)'),
  (
    ChefAction.refrigerate,
    r'^(?:einfrieren|gefriere)(?: fuer (?<number>\d+) stunden?)?$',
  ),
  (ChefAction.serveWith, r'^serviere mit (?:dem |einem |der )?(?<name>.+)$'),
  (ChefAction.remark, '^vorschlag:'),
  (
    ChefAction.loopEnd,
    '^solange (?<name>\\S+) bis (?:$_der$_it )?zur weiterarbeitung bereit\$',
  ),
  // Freie Sätze von kryptografie.de.
  (ChefAction.pour, r'^(?:.* )?servieren$'),
  (ChefAction.simmer, r'\bkoecheln\b'),
  (ChefAction.loop, '^$_der(?<ingredient>.+) (?<name>\\S+)\$'),
].map(_compile).toList();

(ChefAction, RegExp) _compile((ChefAction, String) entry) =>
    (entry.$1, RegExp(entry.$2));

List<ChefStep> _steps(
  String method,
  Map<String, ChefIngredient> ingredients, {
  required bool german,
}) {
  // „und“ verbindet im Deutschen zwei Anweisungen.
  if (german) method = method.replaceAll(' und ', '. ');
  final steps = [
    for (final sentence in method.split('.'))
      if (sentence.trim().isNotEmpty)
        _step(sentence.trim(), ingredients, german: german),
  ];
  final open = <int>[];
  for (final (i, step) in steps.indexed) {
    switch (step.action) {
      case ChefAction.loop:
        open.add(i);
      case ChefAction.loopEnd:
        if (open.isEmpty || !_closes(steps[open.last].name!, step.name!)) {
          throw ChefSyntaxError('error_chef_loop_end', step.sentence);
        }
        final start = open.removeLast();
        step.jump = start;
        steps[start].jump = i;
      case ChefAction.setAside:
        if (open.isEmpty) {
          throw ChefSyntaxError('error_chef_set_aside', step.sentence);
        }
        // Das Ende steht erst später fest; bis dahin zeigt es auf den Anfang.
        step.jump = open.last;
      case _:
    }
  }
  if (open.isNotEmpty) {
    throw ChefSyntaxError('error_chef_loop_open', steps[open.last].sentence);
  }
  for (final step in steps) {
    if (step.action == ChefAction.setAside) step.jump = steps[step.jump].jump;
  }
  return steps;
}

/// Passt „until sifted“ zu „sift“? Im Deutschen steht zweimal dasselbe Wort.
bool _closes(String verb, String end) =>
    end == verb ||
    end == '${verb}n' ||
    end == '${verb}d' ||
    end == '${verb}ed' ||
    end == '$verb${verb[verb.length - 1]}ed' ||
    (verb.endsWith('y') && end == '${verb.substring(0, verb.length - 1)}ied');

ChefStep _step(
  String sentence,
  Map<String, ChefIngredient> ingredients, {
  required bool german,
}) {
  for (final (action, pattern) in german ? _german : _english) {
    final match = pattern.firstMatch(sentence);
    if (match == null) continue;
    String? group(String name) =>
        match.groupNames.contains(name) ? match.namedGroup(name) : null;
    int? number(String name) => switch (group(name)) {
      final text? =>
        int.tryParse(text) ??
            (throw ChefSyntaxError('error_chef_step', sentence)),
      null => null,
    };
    int place(String name) {
      final value = number(name) ?? 1;
      if (value < 1 || value > _maxContainers) {
        throw ChefSyntaxError('error_chef_place', sentence);
      }
      return value - 1;
    }

    final ingredient = group('ingredient');
    if (ingredient != null && !ingredients.containsKey(ingredient)) {
      // Eine Schleife passt auf fast jeden Satz: dann ist er unbekannt.
      throw ChefSyntaxError(
        action == ChefAction.loop ? 'error_chef_step' : 'error_chef_unknown',
        sentence,
      );
    }
    return ChefStep(
      action,
      sentence,
      ingredient: ingredient,
      bowl: place('bowl'),
      dish: place('dish'),
      number: number('number'),
      name: group('name'),
    );
  }
  throw ChefSyntaxError('error_chef_step', sentence);
}

/// Höchste Nummer einer Schüssel oder Form.
const _maxContainers = 1000;
