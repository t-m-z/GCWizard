/// Bacon-Chiffre in einem Text suchen: das Tool.
library;

import '../../../domain/bacon/bacon.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BaconAnalyzeTool extends CalcTool<BaconAnalyzeModel> {
  const BaconAnalyzeTool();

  @override
  ToolDefinition get definition => baconAnalyzeDefinition;

  @override
  BaconAnalyzeModel create(FieldValues values) => (
    input: values.text('input'),
    full: values.choice('alphabet') == 'full',
    swapped: values.flag('swapped'),
  );

  @override
  Result<ToolOutput> run(BaconAnalyzeModel model, RunContext ctx) {
    TextOutput read(String code) => TextOutput(
      decodeBacon(model.swapped ? swapBacon(code) : code, full: model.full),
    );

    final compact = model.input.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (compact.isEmpty) return const Ok(TextOutput(''));
    // Der Text ist schon ein Code.
    if (RegExp(r'^[AB]+$').hasMatch(compact)) return Ok(read(compact));
    if (RegExp(r'^[01]+$').hasMatch(compact)) {
      return Ok(read(baconFromBinary(compact)));
    }

    final letters = model.input.split('');
    final initials = [
      for (final word in model.input.split(RegExp(r'\s+')))
        if (word.isNotEmpty) word[0],
    ];
    return Ok(
      SectionsOutput([
        for (final (key, chars) in [('words', initials), ('letters', letters)])
          for (final (rule, sign) in [
            ('case', _byCase),
            ('half', _byHalf),
          ]) ...[
            (
              labelKey: 'bacon_analyze.${key}_$rule',
              output: read(chars.map(sign).join()),
            ),
            (
              labelKey: 'bacon_analyze.code',
              output: TextOutput(chars.map(sign).join()),
            ),
          ],
      ]),
    );
  }

  /// Großbuchstaben sind A, Kleinbuchstaben B.
  static String _byCase(String char) => RegExp('[A-Z]').hasMatch(char)
      ? 'A'
      : RegExp('[a-z]').hasMatch(char)
      ? 'B'
      : '';

  /// A bis M sind A, N bis Z sind B.
  static String _byHalf(String char) => RegExp('[A-Ma-m]').hasMatch(char)
      ? 'A'
      : RegExp('[N-Zn-z]').hasMatch(char)
      ? 'B'
      : '';
}

ToolEntry createEntry() => const ToolEntry(BaconAnalyzeTool());
