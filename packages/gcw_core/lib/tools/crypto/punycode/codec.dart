/// Punycode nach RFC 3492, für einen Abschnitt einer Domain ohne `xn--`.
library;

const _base = 36, _tMin = 1, _tMax = 26;
const _maxRune = 0x10FFFF;
const _digits = 'abcdefghijklmnopqrstuvwxyz0123456789';

/// Schwelle der Stelle [k] (RFC 3492, 6.1).
int _threshold(int k, int bias) => (k - bias).clamp(_tMin, _tMax);

int _adapt(int delta, int length, {required bool first}) {
  delta = first ? delta ~/ 700 : delta ~/ 2;
  delta += delta ~/ length;
  var k = 0;
  while (delta > (_base - _tMin) * _tMax ~/ 2) {
    delta ~/= _base - _tMin;
    k += _base;
  }
  return k + (_base - _tMin + 1) * delta ~/ (delta + 38);
}

String encodePunycode(String input) {
  final runes = input.runes.toList();
  final basic = runes.where((rune) => rune < 0x80).toList();
  final output = StringBuffer(String.fromCharCodes(basic));
  if (basic.isNotEmpty) output.write('-');

  var done = basic.length;
  var rune = 0x80, delta = 0, bias = 72;
  while (done < runes.length) {
    // Das kleinste Zeichen, das noch fehlt.
    final next = runes.where((r) => r >= rune).reduce((a, b) => a < b ? a : b);
    delta += (next - rune) * (done + 1);
    rune = next;
    for (final current in runes) {
      if (current < rune) delta++;
      if (current != rune) continue;
      var q = delta;
      for (var k = _base; ; k += _base) {
        final t = _threshold(k, bias);
        if (q < t) break;
        output.write(_digits[t + (q - t) % (_base - t)]);
        q = (q - t) ~/ (_base - t);
      }
      output.write(_digits[q]);
      bias = _adapt(delta, done + 1, first: done == basic.length);
      delta = 0;
      done++;
    }
    delta++;
    rune++;
  }
  return '$output';
}

/// `null`, wenn [input] kein Punycode ist.
String? decodePunycode(String input) {
  final split = input.lastIndexOf('-');
  final output = split > 0
      ? input.substring(0, split).codeUnits.toList()
      : <int>[];
  if (output.any((unit) => unit >= 0x80)) return null;

  final code = input.substring(split + 1).toLowerCase();
  var rune = 0x80, i = 0, bias = 72;
  for (var index = 0; index < code.length;) {
    final start = i;
    for (var k = _base, weight = 1; ; k += _base) {
      if (index >= code.length) return null;
      final digit = _digits.indexOf(code[index++]);
      if (digit < 0) return null;
      i += digit * weight;
      // Größer kann kein gültiges Zeichen werden (RFC 3492, 6.4).
      if (i > 0x7FFFFFFF) return null;
      final t = _threshold(k, bias);
      if (digit < t) break;
      weight *= _base - t;
    }
    final length = output.length + 1;
    bias = _adapt(i - start, length, first: start == 0);
    rune += i ~/ length;
    // Einzelne Hälften eines Ersatzpaars sind keine Zeichen.
    if (rune > _maxRune || (rune >= 0xD800 && rune <= 0xDFFF)) return null;
    i %= length;
    output.insert(i++, rune);
  }
  return String.fromCharCodes(output);
}
