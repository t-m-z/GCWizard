/// Judoon: Laute der Außerirdischen aus „Doctor Who“: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _sounds = {
  'a': 'blo',
  'b': 'bo',
  'c': 'co',
  'd': 'do',
  'e': 'flo',
  'f': 'fo',
  'g': 'go',
  'h': 'ho',
  'i': 'kro',
  'j': 'jo',
  'k': 'kno',
  'l': 'lo',
  'm': 'mo',
  'n': 'no',
  'o': 'plo',
  'p': 'po',
  'q': 'qwo',
  'r': 'ro',
  's': 'so',
  't': 'to',
  'u': 'tro',
  'v': 'vo',
  'w': 'wo',
  'x': 'xo',
  'y': 'yo',
  'z': 'zo',
  ' ': 'sho',
  '_': 'œ',
  '!': 'sco',
  '?': 'spo',
  '.': 'bla',
  '"': 'cho',
  '(': 'pra',
  ')': 'pla',
  '\\': 'gra',
  '0': 'za',
  '1': 'ha',
  '2': 'ta',
  '3': 'tra',
  '4': 'fa',
  '5': 'fla',
  '6': 'sa',
  '7': 'schla',
  '8': 'ga',
  '9': 'na',
};

final class JudoonTool extends CodecTool<JudoonModel> {
  const JudoonTool();

  @override
  ToolDefinition get definition => judoonDefinition;

  @override
  JudoonModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(JudoonModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(JudoonModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(JudoonModel model, {required bool decrypt}) {
    final input = model.input.trim();
    if (input.isEmpty) return const Ok(TextOutput(''));
    return Ok(
      TextOutput(
        decrypt
            ? input
                  .toLowerCase()
                  .split(RegExp(r'\s+'))
                  .map((sound) => _chars[sound] ?? '□')
                  .join()
            : input
                  .toLowerCase()
                  .split('')
                  .map((char) => _sounds[char] ?? '□')
                  .join(' '),
      ),
    );
  }

  static final _chars = {
    for (final MapEntry(:key, :value) in _sounds.entries) value: key,
  };
}

ToolEntry createEntry() => const ToolEntry(JudoonTool());
