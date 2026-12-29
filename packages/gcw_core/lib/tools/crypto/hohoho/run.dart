/// Hohoho!, Brainf**k für den Weihnachtsmann: das Tool.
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

const _hohoho = BrainfkVariant(
  [
    'HoHoho',
    'hoHoHo',
    'HoHoHo',
    'hohoho',
    'hoHoho',
    'HohoHo',
    'Hohoho',
    'hohoHo',
  ],
  caseSensitive: true,
  size: 6,
);

final class HohohoTool extends CodecTool<HohohoModel> {
  const HohohoTool();

  @override
  ToolDefinition get definition => hohohoDefinition;

  @override
  HohohoModel create(FieldValues values) => (
    input: values.text('input'),
    programInput: values.mode == 'decode' ? values.text('program_input') : '',
  );

  @override
  Result<ToolOutput> encode(HohohoModel model, RunContext ctx) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final wrong = characterAbove(model.input, 255);
    if (wrong != null) return characterNotPossible(wrong);
    final code = _hohoho.fromBrainfk(generateBrainfk(model.input));
    // Vor jedem großen H beginnt ein neuer Ruf.
    return Ok(TextOutput('${code.replaceAll(RegExp('(?<=.)H'), '! H')}!'));
  }

  @override
  FutureOr<Result<ToolOutput>> decode(HohohoModel model, RunContext ctx) {
    final code = model.input.replaceAll(RegExp(r'[!\s]'), '');
    if (!RegExp(r'^(?:[Hh]o[Hh]o[Hh]o)*$').hasMatch(code)) {
      return const Err(
        AppException('error_hohoho_program', fields: {'field': 'input'}),
      );
    }
    return runProgram(
      ctx,
      (run) =>
          interpretBrainfk(run, _hohoho.toBrainfk(code), model.programInput),
      stepLimit: 50000000,
    );
  }
}

ToolEntry createEntry() => const ToolEntry(HohohoTool());
