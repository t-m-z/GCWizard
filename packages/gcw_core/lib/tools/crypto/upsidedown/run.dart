/// Text auf dem Kopf: Zeichen drehen und Reihenfolge umkehren: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UpsideDownTool extends CodecTool<UpsideDownModel> {
  const UpsideDownTool();

  @override
  ToolDefinition get definition => upsideDownDefinition;

  @override
  UpsideDownModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(UpsideDownModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(UpsideDownModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    UpsideDownModel model, {
    required bool decrypt,
  }) {
    final flip = decrypt
        ? {for (final e in _flipped.entries) e.value: e.key}
        : _flipped;
    // Das gedrehte j besteht aus zwei Zeichen.
    final input = decrypt ? model.input.replaceAll('ſ̣', 'j') : model.input;
    return Ok(
      TextOutput(
        [
          for (final rune in input.runes.toList().reversed)
            flip[String.fromCharCode(rune)] ?? String.fromCharCode(rune),
        ].join(),
      ),
    );
  }

  static const _flipped = {
    '0': '0',
    '1': '⇂',
    '2': 'ζ',
    '3': 'Ɛ',
    '4': '߈',
    '5': 'ဌ',
    '6': '9',
    '7': 'L',
    '8': '8',
    '9': '6',
    'a': 'ɐ',
    'b': 'q',
    'c': 'ɔ',
    'd': 'p',
    'e': 'ǝ',
    'f': 'ɟ',
    'g': 'ᵷ',
    'h': 'ɥ',
    'i': '!',
    'j': 'ſ̣',
    'k': 'ʞ',
    'l': 'l',
    'm': 'ɯ',
    'n': 'u',
    'o': 'o',
    'p': 'd',
    'q': 'b',
    'r': 'ɹ',
    's': 's',
    't': 'ʇ',
    'u': 'n',
    'v': 'ʌ',
    'w': 'ʍ',
    'x': 'x',
    'y': 'ʎ',
    'z': 'z',
    'A': 'Ɐ',
    'B': 'ꓭ',
    'C': 'Ɔ',
    'D': 'ꓷ',
    'E': 'Ǝ',
    'F': 'Ⅎ',
    'G': '⅁',
    'H': 'H',
    'I': 'I',
    'J': 'ꓩ',
    'K': 'ꓘ',
    'L': '⅂',
    'M': 'ꟽ',
    'N': 'N',
    'O': 'O',
    'P': 'Ԁ',
    'Q': 'Ꝺ',
    'R': 'ꓤ',
    'S': 'S',
    'T': 'Ʇ',
    'U': 'Ո',
    'V': 'Ʌ',
    'W': 'M',
    'X': 'X',
    'Y': '⅄',
    'Z': 'Z',
    ' ': ' ',
    '.': '˙',
    ':': ':',
    ',': "'",
    '-': '-',
    '_': '‾',
    '+': '+',
    '*': '*',
    '#': '#',
    '~': '~',
    '?': '¿',
    '!': '¡',
    '/': '\\',
    '\\': '/',
    '[': ']',
    ']': '[',
    '(': ')',
    ')': '(',
    '=': '=',
    '"': '„',
    '&': '⅋',
    '>': '<',
    '<': '>',
    '«': '»',
    '»': '«',
    "'": ',',
  };
}

ToolEntry createEntry() => const ToolEntry(UpsideDownTool());
