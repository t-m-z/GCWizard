/// ASCII und Unicode: Zeichen als Zahlen: das Tool.
library;

import 'dart:convert';
import 'dart:math';

import '../../../domain/crosstotals/output.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AsciiValuesTool extends CodecTool<AsciiValuesModel> {
  const AsciiValuesTool();

  @override
  ToolDefinition get definition => asciiValuesDefinition;

  @override
  AsciiValuesModel create(FieldValues values) => (
    input: values.text('input'),
    base: int.parse(values.choice('base')),
    digits: values.integer('digits'),
  );

  @override
  Result<ToolOutput> encode(AsciiValuesModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(AsciiValuesModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    AsciiValuesModel model, {
    required bool decrypt,
  }) {
    final String text;
    final List<int> values;
    final ToolOutput output;
    if (decrypt) {
      values = _parse(model);
      text = _decode(values);
      output = TextOutput(text);
    } else {
      text = model.input;
      values = text.codeUnits;
      output = TextOutput(
        [
          for (final value in values)
            value
                .toRadixString(model.base)
                .toUpperCase()
                .padLeft(model.digits, '0'),
        ].join(' '),
      );
    }
    if (values.isEmpty) return const Ok(TextOutput(''));
    return Ok(
      SectionsOutput([
        (labelKey: 'asciivalues.result', output: output),
        ...crosstotalSections([
          CrosstotalGroup(values, text: text),
        ], CrosstotalKind.letters),
      ]),
    );
  }

  /// Zahlen aus der Eingabe, bei fester Länge ohne Rücksicht auf Trennzeichen.
  /// Zu große Zahlen fallen weg.
  static List<int> _parse(AsciiValuesModel model) {
    final digit = switch (model.base) {
      2 => '[01]',
      16 => '[0-9A-Fa-f]',
      _ => '[0-9]',
    };
    final groups = [
      for (final match in RegExp('$digit+').allMatches(model.input)) match[0]!,
    ];
    final size = model.digits;
    final all = groups.join();
    return [
      for (final group
          in size == 0
              ? groups
              : [
                  for (var i = 0; i < all.length; i += size)
                    all.substring(i, min(i + size, all.length)),
                ])
        if (int.tryParse(group, radix: model.base) case final value?
            when value <= 0x10FFFF)
          value,
    ];
  }

  /// Bytes, die UTF-8 ergeben, sonst Zeichennummern.
  static String _decode(List<int> values) {
    if (values.every((value) => value <= 0xFF)) {
      try {
        return utf8.decode(values);
      } on FormatException {
        // Dann sind es Zeichennummern wie 228 für ä.
      }
    }
    return String.fromCharCodes(values);
  }
}

ToolEntry createEntry() => const ToolEntry(AsciiValuesTool());
