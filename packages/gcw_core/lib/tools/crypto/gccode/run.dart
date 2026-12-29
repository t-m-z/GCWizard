/// GC-Code: Kennung eines Geocaches und interne Nummer: das Tool.
library;

import '../../../domain/numeral_bases/numeral_bases.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class GCCodeTool extends CodecTool<GCCodeModel> {
  const GCCodeTool();

  @override
  ToolDefinition get definition => gCCodeDefinition;

  @override
  GCCodeModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(GCCodeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(GCCodeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(GCCodeModel model, {required bool decrypt}) {
    var input = model.input.trim().toUpperCase();
    if (input.isEmpty) return const Ok(TextOutput(''));
    if (!decrypt) {
      final id = RegExp(r'^[0-9]+$').hasMatch(input)
          ? BigInt.parse(input)
          : null;
      if (id == null || id > _maxId) {
        return const Err(
          AppException('error_gccode_id', fields: {'field': 'input'}),
        );
      }
      final code = id < BigInt.from(0x10000)
          ? id.toRadixString(16).toUpperCase()
          : convertIntToBase('${id - _offset}', 31, outputAlphabet: _alphabet);
      return Ok(TextOutput('GC$code'));
    }
    if (input.startsWith('GC')) input = input.substring(2);
    // Bis GCFFFF hexadezimal, danach zur Basis 31.
    final hex = input.length < 4 || RegExp('^[0-9A-F]...\$').hasMatch(input);
    final valid = hex ? RegExp(r'^[0-9A-F]+$') : RegExp('^[$_alphabet]+\$');
    if (valid.hasMatch(input)) {
      final id = hex
          ? BigInt.parse(input, radix: 16)
          : BigInt.parse(
                  convertBaseToInt(input, 31, inputAlphabet: _alphabet),
                ) +
                _offset;
      if (id <= _maxId) return Ok(TextOutput('$id'));
    }
    return const Err(
      AppException('error_gccode_code', fields: {'field': 'input'}),
    );
  }

  /// Ohne I, L, O, S und U.
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRTVWXYZ';

  /// `GCG000` folgt auf `GCFFFF`.
  static final _offset = BigInt.from(0x10000 - 16 * 31 * 31 * 31);

  /// Weit über allen vergebenen Nummern.
  static final _maxId = BigInt.from(1000000000000000);
}

ToolEntry createEntry() => const ToolEntry(GCCodeTool());
