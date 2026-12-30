/// Robot Karol: Programme ausführen und Programme für Texte erzeugen.
/// https://de.wikipedia.org/wiki/Robot_Karol
library;

import '../../src/result.dart';
import 'karol_letters.dart';

enum _Command { step, left, right, brick, pickBrick, mark, unmark, halt, none }

const _commands = {
  // Deutsch
  'schritt': _Command.step,
  'linksdrehen': _Command.left,
  'rechtsdrehen': _Command.right,
  'hinlegen': _Command.brick,
  'aufheben': _Command.pickBrick,
  'markesetzen': _Command.mark,
  'markelöschen': _Command.unmark,
  'markeloeschen': _Command.unmark,
  'beenden': _Command.halt,
  'warten': _Command.none,
  'ton': _Command.none,
  // Englisch
  'move': _Command.step,
  'turnleft': _Command.left,
  'turnright': _Command.right,
  'putbrick': _Command.brick,
  'pickbrick': _Command.pickBrick,
  'putbeeper': _Command.mark,
  'pickbeeper': _Command.unmark,
  'turnoff': _Command.halt,
  // Französisch
  'etape': _Command.step,
  'tournergauche': _Command.left,
  'tournerdroit': _Command.right,
  'allonger': _Command.brick,
  'ramasser': _Command.pickBrick,
  'marqueetablie': _Command.mark,
  'marquesuppression': _Command.unmark,
  'finir': _Command.halt,
  'attendre': _Command.none,
  'son': _Command.none,
};

const karolRed = 0xFFF44336, karolYellow = 0xFFFFFF00;

/// Farben der Steine wie in der alten App. Hell- und Dunkelorange waren dort
/// auf Deutsch und Französisch vertauscht.
const _colors = {
  ...{'weiß': 0xFFFFFFFF, 'weiss': 0xFFFFFFFF, 'schwarz': 0xFF000000},
  ...{'hellrot': 0xFFFF5252, 'hellgelb': 0xFFFFF9C4, 'hellgrün': 0xFF8BC34A},
  ...{'hellgruen': 0xFF8BC34A, 'hellcyan': 0xFF18FFFF, 'hellblau': 0xFF03A9F4},
  ...{'hellmagenta': 0xFFFF80AB, 'rot': karolRed, 'gelb': karolYellow},
  ...{'grün': 0xFF4CAF50, 'gruen': 0xFF4CAF50, 'cyan': 0xFF00BCD4},
  ...{'blau': 0xFF2196F3, 'magenta': 0xFFE040FB, 'dunkelrot': 0xFFB71C1C},
  ...{'dunkelgelb': 0xFFFFEB3B, 'dunkelgrün': 0xFF1B5E20},
  ...{'dunkelgruen': 0xFF1B5E20, 'dunkelcyan': 0xFF006064},
  ...{'dunkelblau': 0xFF0D47A1, 'dunkelmagenta': 0xFF9C27B0},
  ...{'orange': 0xFFFF9800, 'hellorange': 0xFFFFAB40},
  ...{'dunkelorange': 0xFFFF5722, 'braun': 0xFF795548},
  'dunkelbraun': 0xFF3E2723,
  // Englisch
  ...{'white': 0xFFFFFFFF, 'black': 0xFF000000, 'lightred': 0xFFFF5252},
  ...{'lightyellow': 0xFFFFF9C4, 'lightgreen': 0xFF8BC34A},
  ...{'lightcyan': 0xFF18FFFF, 'lightblue': 0xFF03A9F4},
  ...{'lightmagenta': 0xFFFF80AB, 'red': karolRed, 'yellow': karolYellow},
  ...{'green': 0xFF4CAF50, 'blue': 0xFF2196F3, 'darkred': 0xFFB71C1C},
  ...{'darkyellow': 0xFFFFEB3B, 'darkgreen': 0xFF1B5E20},
  ...{'darkcyan': 0xFF006064, 'darkblue': 0xFF0D47A1},
  ...{'darkmagenta': 0xFF9C27B0, 'lightorange': 0xFFFFAB40},
  ...{'darkorange': 0xFFFF5722, 'brown': 0xFF795548, 'darkbrown': 0xFF3E2723},
  // Französisch
  ...{'blanc': 0xFFFFFFFF, 'noir': 0xFF000000, 'rougeclair': 0xFFFF5252},
  ...{'jauneclair': 0xFFFFF9C4, 'vertclair': 0xFF8BC34A},
  ...{'cyanclair': 0xFF18FFFF, 'bleuclair': 0xFF03A9F4},
  ...{'magentaclair': 0xFFFF80AB, 'rouge': karolRed, 'jaune': karolYellow},
  ...{'vert': 0xFF4CAF50, 'bleu': 0xFF2196F3, 'rougefonce': 0xFFB71C1C},
  ...{'jaunefonce': 0xFFFFEB3B, 'vertfonce': 0xFF1B5E20},
  ...{'cyanfonce': 0xFF006064, 'bleufonce': 0xFF0D47A1},
  ...{'magentafonce': 0xFF9C27B0, 'orangeclair': 0xFFFFAB40},
  ...{'orangefonce': 0xFFFF5722, 'brun': 0xFF795548, 'brunfonce': 0xFF3E2723},
};

/// Welt nach dem Lauf: Farbe je belegtem Feld, dazu Wörter, die kein Befehl
/// sind (jedes einmal).
typedef KarolWorld = ({Map<(int, int), int> cells, List<String> unknown});

/// Blickrichtungen gegen den Uhrzeigersinn: unten, rechts, oben, links.
const _directions = [(0, 1), (1, 0), (0, -1), (-1, 0)];

/// Führt [program] aus. Karol steht oben links und schaut nach unten. Einen
/// Stein legt er vor sich, eine Marke dorthin, wo er steht.
KarolWorld runKarol(String program) {
  final cells = <(int, int), int>{};
  final unknown = <String>{};
  var (x, y, facing) = (0, 0, 0);
  // Ein Befehl, vielleicht mit Klammer: Schritt(3), Hinlegen(hell rot).
  final word = RegExp(r'([\p{L}]+)(?:\s*\(([^()]*)\))?', unicode: true);
  for (final match in word.allMatches(program)) {
    final command = _commands[_plain(match[1]!)];
    final argument = _plain(match[2] ?? '');
    final (dx, dy) = _directions[facing];
    switch (command) {
      case null:
        unknown.add(match[1]!);
      case _Command.step:
        // Mehr passt in kein Bild; so bleiben die Zahlen klein.
        final count = argument.isEmpty ? 1 : int.tryParse(argument) ?? 1;
        x += dx * count.clamp(0, 1000000);
        y += dy * count.clamp(0, 1000000);
      case _Command.left:
        facing = (facing + 1) % 4;
      case _Command.right:
        facing = (facing + 3) % 4;
      case _Command.brick:
        cells[(x + dx, y + dy)] = _colors[argument] ?? karolRed;
      case _Command.pickBrick:
        cells.remove((x + dx, y + dy));
      case _Command.mark:
        cells[(x, y)] = karolYellow;
      case _Command.unmark:
        cells.remove((x, y));
      case _Command.halt:
        return (cells: cells, unknown: [...unknown]);
      case _Command.none:
        break;
    }
  }
  return (cells: cells, unknown: [...unknown]);
}

String _plain(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'\s'), '')
    .replaceAll(RegExp('[éè]'), 'e');

/// Namen der Befehle, mit denen Programme entstehen.
const _names = {
  'de': (
    step: 'schritt',
    left: 'linksdrehen',
    right: 'rechtsdrehen',
    mark: 'markesetzen',
  ),
  'en': (step: 'move', left: 'turnleft', right: 'turnright', mark: 'putbeeper'),
  'fr': (
    step: 'etape',
    left: 'tournergauche',
    right: 'tournerdroit',
    mark: 'marqueetablie',
  ),
};

/// Zeilenabstand: sieben Felder Schrift, zwei Felder Luft.
const _lineHeight = 9;

/// Programm in der Sprache [language], das [text] schreibt.
Result<String> writeKarol(String text, String language) {
  final path = StringBuffer();
  for (final line in text.trim().toUpperCase().split(RegExp(r'\r?\n'))) {
    var width = 0;
    for (final rune in line.runes) {
      final char = String.fromCharCode(rune);
      final letter = karolLetters[char];
      if (letter == null) {
        return Err(
          AppException(
            'error_karol_robot_character',
            fields: {'field': 'input', 'character': char},
          ),
        );
      }
      path.write(letter);
      width += _width(letter);
    }
    // Zurück zum Zeilenanfang und eine Zeile tiefer.
    path.write('rs${width}ls$_lineHeight');
  }
  final names = _names[language]!;
  return Ok(
    [
      for (final match in _tokens.allMatches('$path'))
        switch (match[0]![0]) {
          'l' => names.left,
          'r' => names.right,
          'm' => names.mark,
          _ when match[1]!.isEmpty => names.step,
          // Karel kennt nur einzelne Schritte.
          _ when language == 'en' => List.filled(
            int.parse(match[1]!),
            names.step,
          ).join(' '),
          _ => '${names.step}(${match[1]})',
        },
    ].join(' '),
  );
}

final _tokens = RegExp(r'[lmr]|s(\d*)');

/// Um so viele Felder rückt der Roboter nach rechts.
int _width(String path) {
  var (x, facing) = (0, 0);
  for (final match in _tokens.allMatches(path)) {
    switch (match[0]![0]) {
      case 'l':
        facing = (facing + 1) % 4;
      case 'r':
        facing = (facing + 3) % 4;
      case 's':
        x += _directions[facing].$1 * (int.tryParse(match[1]!) ?? 1);
    }
  }
  return x;
}
