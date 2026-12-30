/// Piet nach der Beschreibung von David Morgan-Mar.
library;

import '../../../../domain/esoteric/program.dart';
import 'piet_image.dart';

/// Befehle nach Farbwechsel: Schritte im Farbton mal 3, dazu Schritte in der
/// Helligkeit.
const _commands = [
  '', 'push', 'pop', //
  'add', 'subtract', 'multiply',
  'divide', 'mod', 'not',
  'greater', 'pointer', 'switch',
  'duplicate', 'roll', 'in(number)',
  'in(char)', 'out(number)', 'out(char)',
];

/// Zahlen mit mehr Bits rechnet das Tool nicht.
const _bitLimit = 10000;

const _stackLimit = 1000000;

final _four = BigInt.from(4);

final _number = RegExp(r'^\s*([+-]?\d{1,3000})');

/// Ein Schritt: Stelle (Codel) danach, Befehl, Stapel danach.
typedef PietStep = ({int x, int y, String command, String stack});

/// Führt das Programm in [blocks] aus. Befehle, denen Werte fehlen, zählen
/// nicht.
Future<void> interpretPiet(
  ProgramRun run,
  PietBlocks blocks,
  String input, {
  List<PietStep>? trace,
}) async {
  final (:width, :height, codel: _, :cells) = blocks.image;
  var rest = input.isEmpty || input.endsWith('\n') ? input : '$input\n';
  final stack = <BigInt>[];
  var cell = 0, direction = 0, chooser = 0;

  /// Das Codel neben [from] in Laufrichtung, -1 bei Schwarz und am Rand.
  int neighbour(int from) {
    final x = from % width;
    final next = switch (direction) {
      0 => x < width - 1 ? from + 1 : -1,
      1 => from + width < cells.length ? from + width : -1,
      2 => x > 0 ? from - 1 : -1,
      _ => from >= width ? from - width : -1,
    };
    return next < 0 || cells[next] == pietBlack ? -1 : next;
  }

  void push(BigInt value) {
    if (value.bitLength > _bitLimit) {
      throw const ProgramStopped('error_piet_number');
    }
    if (stack.length >= _stackLimit) throw ProgramStopped.memory;
    stack.add(value);
  }

  void needInput() {
    if (input.isEmpty) throw ProgramStopped.noInput;
  }

  void execute(int command, int size) {
    final count = stack.length;
    if (count < _needed[command]) return;
    switch (command) {
      case 1:
        push(BigInt.from(size));
      case 2:
        stack.removeLast();
      case 3 || 4 || 5 || 6 || 7 || 9:
        final top = stack[count - 1], second = stack[count - 2];
        // Teilen durch null: Der Befehl zählt nicht.
        if (top == BigInt.zero && (command == 6 || command == 7)) return;
        stack.length = count - 2;
        push(switch (command) {
          3 => second + top,
          4 => second - top,
          5 => second * top,
          6 => second ~/ top,
          7 => _mod(second, top),
          _ => second > top ? BigInt.one : BigInt.zero,
        });
      case 8:
        push(stack.removeLast() == BigInt.zero ? BigInt.one : BigInt.zero);
      case 10:
        direction = (direction + (stack.removeLast() % _four).toInt()) % 4;
      case 11:
        if (stack.removeLast().isOdd) chooser = 1 - chooser;
      case 12:
        push(stack.last);
      case 13:
        final depth = stack[count - 2];
        if (depth.isNegative || depth > BigInt.from(count - 2)) return;
        final turns = stack.removeLast();
        stack.removeLast();
        if (depth < BigInt.two) return;
        final from = stack.length - depth.toInt();
        final shift = (turns % depth).toInt();
        final part = stack.sublist(from);
        for (final (i, value) in part.indexed) {
          stack[from + (i + shift) % part.length] = value;
        }
      case 14:
        needInput();
        final match = _number.firstMatch(rest);
        if (match == null) return;
        push(BigInt.parse(match[1]!));
        rest = rest.substring(match.end);
      case 15:
        needInput();
        if (rest.isEmpty) return;
        final code = rest.runes.first;
        push(BigInt.from(code));
        rest = rest.substring(code > 0xFFFF ? 2 : 1);
      case 16:
        run.write('${stack.removeLast()}');
      case 17:
        final code = stack.removeLast();
        run.writeCode(code.isValidInt ? code.toInt() : -1);
    }
  }

  if (cells[cell] == pietBlack) return;
  while (true) {
    if (run.step()) await run.pause();
    var command = 0;
    if (cells[cell] < pietWhite) {
      final from = cell;
      var next = -1;
      for (var tries = 0; tries < 8 && next < 0; tries++) {
        next = neighbour(blocks.exit(from, direction, chooser));
        if (next >= 0) break;
        if (tries.isEven) {
          chooser = 1 - chooser;
        } else {
          direction = (direction + 1) % 4;
        }
      }
      if (next < 0) return;
      cell = next;
      final before = cells[from], after = cells[cell];
      if (after < pietWhite) {
        command =
            (after ~/ 3 - before ~/ 3 + 6) % 6 * 3 +
            (after % 3 - before % 3 + 3) % 3;
        execute(command, blocks.size(from));
      }
    } else {
      // Weiß: geradeaus bis zur nächsten Farbe. Kommt der Zeiger an eine
      // Stelle, an der er schon einmal abgebogen ist, endet das Programm.
      final turned = <int>{};
      while (true) {
        final next = neighbour(cell);
        if (next < 0) {
          if (!turned.add(cell * 4 + direction)) return;
          chooser = 1 - chooser;
          direction = (direction + 1) % 4;
          if (run.step()) await run.pause();
          continue;
        }
        cell = next;
        if (cells[cell] < pietWhite) break;
      }
    }
    if (trace != null && trace.length < programTraceLimit) {
      trace.add((
        x: cell % width,
        y: cell ~/ width,
        command: _commands[command],
        stack: _shown(stack),
      ));
    }
  }
}

/// Rest mit dem Vorzeichen des Teilers.
BigInt _mod(BigInt a, BigInt b) {
  final rest = a.remainder(b);
  return rest != BigInt.zero && rest.isNegative != b.isNegative
      ? rest + b
      : rest;
}

/// So viele Werte braucht jeder Befehl auf dem Stapel.
const _needed = [0, 0, 1, 2, 2, 2, 2, 2, 1, 2, 1, 1, 1, 2, 0, 0, 1, 1];

String _shown(List<BigInt> stack) => stack.length > 12
    ? '… ${stack.sublist(stack.length - 12).join(' ')}'
    : stack.join(' ');
