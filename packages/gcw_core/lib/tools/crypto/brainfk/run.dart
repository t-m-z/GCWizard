/// Brainf**k mit seinen Varianten: das Tool.
library;

import 'dart:async';

import '../../../domain/esoteric/brainfk.dart';
import '../../../domain/esoteric/brainfk_variants.dart';
import '../../../domain/esoteric/program.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class BrainfkTool extends CodecTool<BrainfkModel> {
  const BrainfkTool();

  @override
  ToolDefinition get definition => brainfkDefinition;

  @override
  BrainfkModel create(FieldValues values) => (
    input: values.text('input'),
    variant: values.choice('variant'),
    custom: [
      for (final line in values.text('custom').split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ],
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
  );

  @override
  Result<ToolOutput> encode(BrainfkModel model, RunContext ctx) {
    final wrong = characterAbove(model.input, 255);
    if (wrong != null) return characterNotPossible(wrong);
    final code = generateBrainfk(model.input);
    return _variant(model)
        .map((variant) => TextOutput(variant?.fromBrainfk(code) ?? code));
  }

  @override
  FutureOr<Result<ToolOutput>> decode(BrainfkModel model, RunContext ctx) =>
      switch (_variant(model)) {
        Err(:final error) => Err(error),
        Ok(value: final variant) => runProgram(
          ctx,
          (run) => interpretBrainfk(
            run,
            variant?.toBrainfk(model.input) ?? model.input,
            model.programInput,
          ),
          stepLimit: 50000000,
        ),
      };

  /// `null` ist Brainf**k selbst.
  static Result<BrainfkVariant?> _variant(BrainfkModel model) {
    if (model.variant != 'custom') return Ok(brainfkVariants[model.variant]);
    if (model.custom.toSet().length != 8 || model.custom.length != 8) {
      return const Err(
        AppException('error_brainfk_custom', fields: {'field': 'custom'}),
      );
    }
    return Ok(BrainfkVariant(model.custom, separator: ' '));
  }
}

ToolEntry createEntry() => const ToolEntry(BrainfkTool());
