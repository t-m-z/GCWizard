/// Einfache Ersetzung ohne Schlüssel lösen: Von zufälligen Schlüsseln aus
/// werden Buchstaben getauscht, solange der Text dadurch der Sprache ähnlicher
/// wird. Nach SubstitutionBreaker von Jens Guballa (MIT), siehe Quellen.
library;

import 'dart:typed_data';

import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/run_contract.dart';

/// So oft muss dieselbe beste Lösung gefunden werden.
const _confirmations = 3;

/// Danach ist auch ohne Bestätigung Schluss (geprüfte Buchstaben).
const _effort = 1500000000;

/// Bester Schlüssel für [text] (Plätze im Alphabet mit [count] Buchstaben, ab
/// vier): Platz des Klartextbuchstabens zum Platz im Geheimtext.
Future<List<int>> breakSubstitution(
  List<int> text,
  int count,
  Uint16List quadgrams,
  RunContext ctx,
) async {
  final positions = List.generate(
    count,
    (letter) => [
      for (final (i, value) in text.indexed)
        if (value == letter) i,
    ],
  );
  // Immer dieselbe Folge, damit derselbe Text dieselbe Lösung ergibt.
  final random = SeededRandom(1);
  final plain = Uint8List(text.length);
  var best = <int>[];
  var bestFitness = -1;
  var hits = 0;
  var effort = 0;

  int fitness() {
    var sum = 0;
    var index = (plain[0] << 10) | (plain[1] << 5) | plain[2];
    for (var i = 3; i < plain.length; i++) {
      index = ((index & 0x7FFF) << 5) | plain[i];
      sum += quadgrams[index];
    }
    return sum;
  }

  void place(int letter, int value) {
    for (final position in positions[letter]) {
      plain[position] = value;
    }
  }

  while (hits < _confirmations && effort < _effort) {
    final key = random.draw(count, count, repeat: false);
    for (final (value, letter) in key.indexed) {
      place(letter, value);
    }
    var current = fitness();
    var improved = true;
    while (improved) {
      improved = false;
      for (var i = 0; i < count - 1; i++) {
        for (var j = i + 1; j < count; j++) {
          final a = key[i], b = key[j];
          if (positions[a].isEmpty && positions[b].isEmpty) continue;
          place(a, j);
          place(b, i);
          final swapped = fitness();
          if (swapped > current) {
            current = swapped;
            improved = true;
            key[i] = b;
            key[j] = a;
          } else {
            place(a, i);
            place(b, j);
          }
        }
        await ctx.checkpoint();
      }
      effort += count * count ~/ 2 * plain.length;
    }
    if (current > bestFitness) {
      bestFitness = current;
      best = key;
      hits = 1;
    } else if (current == bestFitness) {
      hits++;
    }
  }
  return best;
}
