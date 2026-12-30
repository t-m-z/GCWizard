/// Slash & Pipe: Buchstaben aus geraden und schrägen Strichen: das Tool.
library;

import '../../../domain/stroke_codes/stroke_codes.dart';
import '../../../src/fields.dart';
import '../../../src/key_pad.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _codes = {
  'common': {
    'A': '|',
    'B': '|\\',
    'C': '||',
    'D': '|/',
    'E': '\\',
    'F': '||\\',
    'G': '|||',
    'H': '\\\\',
    'I': '/',
    'J': '|\\\\',
    'K': '||//',
    'L': '|\\/',
    'M': '|\\|',
    'N': '|/|',
    'O': '||/|',
    'P': '|\\|\\',
    'Q': '/\\',
    'R': '\\/',
    'S': '/|',
    'T': '|//',
    'U': '//',
    'V': '||\\\\',
    'W': '\\/||',
    'X': '||/',
    'Y': '|||\\',
    'Z': '||||',
  },
  'underland': {
    'A': '|',
    'B': '|\\',
    'C': '||',
    'D': '|/',
    'E': '\\',
    'F': '||\\',
    'G': '|||',
    'H': '||/',
    'I': '/',
    'J': '|\\\\',
    'K': '|\\|',
    'L': '|\\/',
    'M': '|/\\',
    'N': '|/|',
    'O': '|//',
    'P': '\\\\',
    'Q': '\\|',
    'R': '\\/',
    'S': '/\\',
    'T': '/|',
    'U': '//',
    'V': '||\\\\',
    'W': '||//',
    'X': '|||\\',
    'Y': '|||/',
    'Z': '||||',
  },
  'codeofclaw': {
    'A': '||||',
    'B': '|',
    'C': '|\\',
    'D': '||',
    'E': '\\',
    'F': '|/',
    'G': '|||',
    'H': '||\\',
    'I': '||/',
    'J': '/',
    'K': '|\\\\',
    'L': '|\\|',
    'M': '|\\/',
    'N': '|/\\',
    'O': '|//',
    'P': '|/|',
    'Q': '\\\\',
    'R': '\\/',
    'S': '\\|',
    'T': '/\\',
    'U': '/|',
    'V': '//',
    'W': '||\\\\',
    'X': '||//',
    'Y': '|||\\',
    'Z': '|||/',
  },
};

final class SlashAndPipeTool extends CodecTool<SlashAndPipeModel>
    implements HasKeyPad {
  const SlashAndPipeTool();

  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? KeyPad([
          [
            ...padKeys([values['slash'], values['pipe'], values['backslash']]),
            PadKey.space,
          ],
        ])
      : null;

  @override
  ToolDefinition get definition => slashAndPipeDefinition;

  @override
  SlashAndPipeModel create(FieldValues values) => (
    input: values.text('input'),
    table: values.choice('table'),
    slash: values.text('slash'),
    pipe: values.text('pipe'),
    backslash: values.text('backslash'),
  );

  @override
  Result<ToolOutput> encode(SlashAndPipeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(SlashAndPipeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    SlashAndPipeModel model, {
    required bool decrypt,
  }) {
    final signs = {'/': model.slash, '|': model.pipe, r'\': model.backslash};
    if (!validStrokeSigns(signs.values)) {
      return const Err(
        AppException('error_stroke_signs', fields: {'field': 'slash'}),
      );
    }
    return Ok(
      TextOutput(
        (decrypt ? decodeStrokes : encodeStrokes)(
          model.input,
          _codes[model.table]!,
          signs,
        ),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(SlashAndPipeTool());
