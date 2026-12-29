/// Text und Tastenfolgen auf Telefontasten (ARC-027).
library;

import '../text/text.dart';
import 'phone_models.dart';

/// Ein Zeichen, das im Modell steht, aber nicht zu erreichen ist.
const _unreachable = '□';

/// Ergebnis und der Eingabemodus danach, wie ihn das Telefon anzeigt.
typedef PhoneText = ({String text, String mode});

/// Text zu [presses]: gleiche Tasten hintereinander gehören zusammen, ein
/// Leerzeichen trennt sie. Tasten ohne Belegung fallen weg.
PhoneText decodePhoneKeys(String presses, PhoneModel model) {
  var state = model.start;
  final text = StringBuffer();
  for (final RegExpMatch(:start, :end) in RegExp(
    r'(\S)\1*',
  ).allMatches(presses)) {
    final key = presses[start];
    var count = end - start;
    while (count > 0) {
      final chars = _keysIn(model, state)[key];
      if (chars == null) {
        final next = 'x_?'.contains(key) ? null : model.states[state]![key];
        if (next == null) break;
        state = next;
        count--;
      } else {
        // Hat eine Taste nur ein Zeichen, ist jeder Druck eines.
        final char = chars[chars.length == 1 ? 0 : (count - 1) % chars.length];
        text.write(char);
        state = _after(model, state, char);
        count = chars.length == 1 ? count - 1 : 0;
      }
    }
  }
  return (text: '$text', mode: _shownMode(state));
}

/// Tastenfolgen für [text], mit den nötigen Wechseln des Eingabemodus. Zeichen,
/// die es auf dem Telefon nicht gibt, fallen weg.
PhoneText encodePhoneKeys(String text, PhoneModel model) {
  final available = {
    for (final keys in model.keys.values)
      for (final chars in keys.values) ...chars.split(''),
  };
  // Ein Telefon ohne Kleinbuchstaben schreibt sie groß.
  final onlyUpper = !model.keys.containsKey(PhoneMode.lower);
  var state = model.start;
  final groups = <String>[];
  for (var char in text.split('')) {
    if (onlyUpper && !available.contains(char)) char = char.toUpperCase();
    if (!available.contains(char)) continue;
    final path = _path(model, state, char, '');
    if (path == null) {
      groups.add(_unreachable);
      continue;
    }
    if (path.presses.isNotEmpty) groups.add(path.presses);
    final MapEntry(:key, :value) = _keysIn(
      model,
      path.state,
    ).entries.firstWhere((entry) => entry.value.contains(char));
    groups.add(key * (value.indexOf(char) + 1));
    state = _after(model, path.state, char);
  }
  return (text: groups.join(' '), mode: _shownMode(state));
}

/// Eine Ziffer je Buchstabe, wie bei Vanity-Rufnummern. Umlaute und Akzente
/// werden aufgelöst.
String singlePhoneKeys(String text, PhoneModel model) => encodePhoneKeys(
  removeAccents(text),
  model,
).text.split(' ').map((group) => group.isEmpty ? '' : group[0]).join();

/// Höchstens drei Wechsel des Modus bis zu einem Zustand, der [char] kennt.
({String presses, String state})? _path(
  PhoneModel model,
  String state,
  String char,
  String presses,
) {
  if (_keysIn(model, state).values.any((chars) => chars.contains(char))) {
    return (presses: presses, state: state);
  }
  if (presses.length == 3) return null;
  for (final key in const ['0', '*', '#']) {
    final next = model.states[state]![key];
    if (next == null) continue;
    final path = _path(model, next, char, presses + key);
    if (path != null) return path;
  }
  return null;
}

/// Wo ein Übergang fehlt, gilt der für ein gewöhnliches Zeichen.
String _after(PhoneModel model, String state, String char) {
  final next = model.states[state]!;
  final kind = switch (char) {
    ' ' || '\n' || '¶' => '_',
    '.' || '!' || '?' => '?',
    _ => 'x',
  };
  return next[kind] ?? next['x'] ?? state;
}

Map<String, String> _keysIn(PhoneModel model, String state) =>
    model.keys[switch (_prefix(state)) {
      'ABC' || 'Abc' => PhoneMode.upper,
      'abc' => PhoneMode.lower,
      '123' => PhoneMode.numbers,
      _ => PhoneMode.special,
    }] ??
    const {};

String _prefix(String state) => state.split('_').first;

String _shownMode(String state) =>
    _prefix(state) == 'char' ? '.,?' : _prefix(state);
