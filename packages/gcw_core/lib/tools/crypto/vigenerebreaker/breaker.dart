/// Vigenère ohne Schlüssel lösen: Für jede Schlüssellänge entstehen die
/// Buchstaben des Schlüssels einzeln, verglichen über die Häufigkeit der
/// Buchstabenpaare. Verfahren von Jens Guballa, siehe Quellen.
library;

import 'dart:math' as math;

import '../../../domain/vigenere/vigenere.dart';
import '../../../src/run_contract.dart';

typedef VigenereSolution = ({String key, String text, double fitness});

const _letters = 26;

/// Lösungen für die Schlüssellängen [minLength] bis [maxLength], die beste
/// zuerst. [pairs] ist eine Tabelle aus `bigrams`.
Future<List<VigenereSolution>> breakVigenere(
  String input,
  List<int> pairs,
  VigenereVariant variant, {
  required int minLength,
  required int maxLength,
  required RunContext ctx,
}) async {
  final text = _values(input, others: variant == VigenereVariant.repeatAll);
  final last = math.min(maxLength, text.length);
  final solutions = <VigenereSolution>[];
  for (var length = minLength; length <= last; length++) {
    final key = variant == VigenereVariant.autokey
        ? await _autokey(text, length, pairs, ctx)
        : await _repeated(text, length, pairs, ctx);
    final plain = vigenere(input, key, variant: variant, decrypt: true);
    final shortened = variant == VigenereVariant.autokey ? key : _period(key);
    solutions.add((
      key: String.fromCharCodes(shortened.map((value) => value + 0x41)),
      text: plain,
      fitness: _fitness(plain, pairs),
    ));
    ctx.progress(length - minLength + 1, last - minLength + 1);
  }
  // Die richtige Länge ragt aus ihren Nachbarn heraus.
  double lead(int i) {
    final own = solutions[i].fitness;
    final before = i > 0 ? solutions[i - 1].fitness : own;
    final after = i < solutions.length - 1 ? solutions[i + 1].fitness : own;
    return 2 * own - before - after;
  }

  final order = [for (var i = 0; i < solutions.length; i++) i]
    ..sort((a, b) {
      final byLead = lead(b).compareTo(lead(a));
      return byLead != 0 ? byLead : a.compareTo(b);
    });
  final seen = <String>{};
  return [
    for (final i in order)
      if (seen.add(solutions[i].key)) solutions[i],
  ];
}

/// Zahl der Buchstaben, die für die Lösung zählen.
int countLetters(String input) => _values(input, others: false).length;

/// Buchstaben als 0 bis 25; mit [others] steht -1 für jedes andere Zeichen.
List<int> _values(String text, {required bool others}) => [
  for (final unit in text.codeUnits)
    if (unit >= 0x41 && unit <= 0x5A)
      unit - 0x41
    else if (unit >= 0x61 && unit <= 0x7A)
      unit - 0x61
    else if (others)
      -1,
];

/// Güte eines Textes, 0 bis 100.
double _fitness(String text, List<int> pairs) {
  final values = _values(text, others: false);
  if (values.length < 2) return 0;
  var sum = 0;
  for (var i = 0; i < values.length - 1; i++) {
    sum += pairs[values[i] * _letters + values[i + 1]];
  }
  return sum / 10000 / (values.length - 1);
}

/// Kürzester Schlüssel, der wiederholt dasselbe ergibt: ABCABC ist ABC.
List<int> _period(List<int> key) {
  for (var length = 1; length <= key.length ~/ 2; length++) {
    if (key.length % length != 0) continue;
    var same = true;
    for (var i = length; i < key.length && same; i++) {
      same = key[i] == key[i - length];
    }
    if (same) return key.sublist(0, length);
  }
  return key;
}

/// Bestes Paar aufeinanderfolgender Schlüsselbuchstaben.
typedef _Pair = ({int fitness, int first, int second});

_Pair _best(int Function(int first, int second) fitness) {
  var best = (fitness: 0, first: 0, second: 0);
  for (var first = 0; first < _letters; first++) {
    for (var second = 0; second < _letters; second++) {
      final value = fitness(first, second);
      if (value > best.fitness) {
        best = (fitness: value, first: first, second: second);
      }
    }
  }
  return best;
}

Future<List<int>> _repeated(
  List<int> text,
  int length,
  List<int> pairs,
  RunContext ctx,
) async {
  final found = <_Pair>[];
  for (var index = 0; index < length; index++) {
    found.add(
      _best((first, second) {
        var sum = 0;
        for (var i = index; i < text.length - 1; i += length) {
          final a = text[i], b = text[i + 1];
          if (a < 0 || b < 0) continue;
          sum +=
              pairs[(a - first + _letters) % _letters * _letters +
                  (b - second + _letters) % _letters];
        }
        return sum;
      }),
    );
    await ctx.checkpoint();
  }
  // Jeder Buchstabe kommt in zwei Paaren vor; es zählt das bessere.
  return [
    for (var i = 0; i < length; i++)
      if (found[(i - 1) % length] case final before
          when before.fitness > found[i].fitness)
        before.second
      else
        found[i].first,
  ];
}

Future<List<int>> _autokey(
  List<int> text,
  int length,
  List<int> pairs,
  RunContext ctx,
) async {
  final found = <_Pair>[];
  for (var index = 0; index < length; index++) {
    found.add(
      _best((first, second) {
        var sum = 0;
        for (var i = index; i < text.length - 1; i += length) {
          // Der entschlüsselte Buchstabe ist der Schlüssel eine Länge weiter.
          first = (text[i] - first + _letters) % _letters;
          second = (text[i + 1] - second + _letters) % _letters;
          sum += pairs[first * _letters + second];
        }
        return sum;
      }),
    );
    await ctx.checkpoint();
  }
  // Anders als bei [_repeated] gibt es vor dem ersten Buchstaben keinen: Der
  // zweite des letzten Paares gehört schon zum Klartext.
  return [
    for (var i = 0; i < length; i++)
      if (i > 0 && found[i - 1].fitness > found[i].fitness)
        found[i - 1].second
      else
        found[i].first,
  ];
}
