/// Houdini-Code: Wörter der Bühnenshow für 1 bis 10 oder A bis J: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HoudiniTool extends CodecTool<HoudiniModel> {
  const HoudiniTool();

  @override
  ToolDefinition get definition => houdiniDefinition;

  @override
  HoudiniModel create(FieldValues values) => (
    input: values.text('input'),
    letters: values.choice('target') == 'letters',
  );

  @override
  Result<ToolOutput> encode(HoudiniModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(HoudiniModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(HoudiniModel model, {required bool decrypt}) {
    final (:input, :letters) = model;
    if (letters) {
      return Ok(
        TextOutput(
          decrypt
              ? _read(input, 'ABCDEFGHIJ'.split(''))
              : _write(input.toUpperCase(), 'ABCDEFGHIJ'),
        ),
      );
    }
    final zero = decrypt
        ? _read(input, '1234567890'.split(''))
        : _write(input, '1234567890');
    final ten = decrypt
        ? _read(input, ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'])
        : _write(input.replaceAll('10', '0'), '1234567890');
    if (zero == ten) return Ok(TextOutput(zero));
    return Ok(
      SectionsOutput([
        (labelKey: 'houdini.zero', output: TextOutput(zero)),
        (labelKey: 'houdini.ten', output: TextOutput(ten)),
      ]),
    );
  }

  static const _words = [
    'PRAY',
    'ANSWER',
    'SAY',
    'NOW',
    'TELL',
    'PLEASE',
    'SPEAK',
    'QUICKLY',
    'LOOK',
    'BE QUICK',
  ];

  /// Ersetzt jedes Zeichen aus [signs] durch sein Wort.
  static String _write(String input, String signs) => input
      .split('')
      .map((char) {
        final i = char.isEmpty ? -1 : signs.indexOf(char);
        return i < 0 ? char : '${_words[i]} ';
      })
      .join()
      .trim();

  /// Ersetzt jedes Wort durch sein Zeichen aus [signs].
  static String _read(String input, List<String> signs) {
    final words = [for (final word in _words) word.replaceAll(' ', '')];
    return input
        .toUpperCase()
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAllMapped(
          RegExp(words.join('|')),
          (match) => signs[words.indexOf(match[0]!)],
        );
  }
}

ToolEntry createEntry() => const ToolEntry(HoudiniTool());
