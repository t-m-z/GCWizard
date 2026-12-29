/// Major-System: Wörter als Ziffern merken: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Regeln einer Sprache: Buchstaben, die Laute trennen, Laute aus mehreren
/// Buchstaben, Ziffer je Laut. Buchstaben ohne Ziffer zählen nicht.
typedef _Rules = ({
  String silent,
  Map<String, String> sounds,
  Map<String, String> digits,
});

const _digitOf = {
  's': '0', 'z': '0', 't': '1', 'd': '1', 'n': '2', 'm': '3', //
  'r': '4', 'l': '5', 'j': '6', 'g': '7', 'k': '7', 'b': '9', 'p': '9',
  'f': '8',
};

const _rules = <String, _Rules>{
  'de': (
    silent: 'aeiouqxy',
    sounds: {'sch': 'j', 'ch': 'j', 'ck': 'k', 'ph': 'f'},
    digits: {..._digitOf, 'c': '7', 'v': '8', 'w': '8'},
  ),
  'en': (
    silent: 'aeiouwxy',
    sounds: {'sh': 'j', 'ch': 'j', 'ck': 'k', 'ph': 'f', 'th': 't'},
    digits: {..._digitOf, 'c': '7', 'q': '7', 'v': '8'},
  ),
  'fr': (
    silent: 'aeiouwxy',
    sounds: {'gn': 'n', 'ng': 'n', 'ch': 'j', 'sh': 'j', 'ph': 'f'},
    digits: {..._digitOf, 'c': '7', 'v': '8'},
  ),
  'pl': (silent: 'aeiouvhxy', sounds: {}, digits: {..._digitOf, 'w': '8'}),
};

final class MajorSystemTool extends CalcTool<MajorSystemModel> {
  const MajorSystemTool();

  @override
  ToolDefinition get definition => majorSystemDefinition;

  @override
  MajorSystemModel create(FieldValues values) => (
    input: values.text('input'),
    language: values.choice('language'),
    capitalizedOnly: values.flag('capitalized_only'),
  );

  @override
  Result<ToolOutput> run(MajorSystemModel model, RunContext ctx) {
    // ß klingt wie s, darf aber mit dem Folgenden kein „sch“ ergeben.
    final digits = _words(
      model,
      model.input.replaceAll('ß', 'z'),
    ).map((word) => _digits(word, _rules[model.language]!)).join(' ').trim();
    return Ok(
      SectionsOutput([
        (labelKey: 'result', output: TextOutput(digits)),
        (
          labelKey: 'major_system.cleaned',
          output: TextOutput(_words(model, model.input).join(' ')),
        ),
      ]),
    );
  }

  /// Wörter nur aus kleinen Buchstaben ohne Akzente.
  static List<String> _words(MajorSystemModel model, String text) => [
    for (final match in RegExp('[a-zA-Z]+').allMatches(stripDiacritics(text)))
      if (!model.capitalizedOnly || isUpperCase(match[0]![0]))
        match[0]!.toLowerCase(),
  ];

  static String _digits(String word, _Rules rules) =>
      word.split(RegExp('[${rules.silent}]+')).map((group) {
        var sounds = group.replaceAllMapped(
          RegExp(r'(.)\1+'),
          (match) => match[1]!,
        );
        rules.sounds.forEach((letters, sound) {
          sounds = sounds.replaceAll(letters, sound);
        });
        return sounds
            .split('')
            .map((sound) => rules.digits[sound] ?? '')
            .join();
      }).join();
}

ToolEntry createEntry() => const ToolEntry(MajorSystemTool());
