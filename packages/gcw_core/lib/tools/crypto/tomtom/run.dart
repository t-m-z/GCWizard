/// TomTom-Code: Buchstaben aus schrägen Strichen: das Tool.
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
  'A': '/',
  'B': '//',
  'C': '///',
  'D': '////',
  'E': '/\\',
  'F': '//\\',
  'G': '///\\',
  'H': '/\\\\',
  'I': '/\\\\\\',
  'J': '\\/',
  'K': '\\\\/',
  'L': '\\\\\\/',
  'M': '\\//',
  'N': '\\///',
  'O': '/\\/',
  'P': '//\\/',
  'Q': '/\\\\/',
  'R': '/\\//',
  'S': '\\/\\',
  'T': '\\\\/\\',
  'U': '\\//\\',
  'V': '\\/\\\\',
  'W': '//\\\\',
  'X': '\\\\//',
  'Y': '\\/\\/',
  'Z': '/\\/\\',
};

final class TomTomTool extends CodecTool<TomTomModel> implements HasKeyPad {
  const TomTomTool();

  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? KeyPad([
          [
            ...padKeys([
              values['slash'],
              values['backslash'],
              '${values['slash']}${values['backslash']}',
              '${values['backslash']}${values['slash']}',
            ]),
            PadKey.space,
          ],
        ])
      : null;

  @override
  ToolDefinition get definition => tomTomDefinition;

  @override
  TomTomModel create(FieldValues values) => (
    input: values.text('input'),
    slash: values.text('slash'),
    backslash: values.text('backslash'),
  );

  @override
  Result<ToolOutput> encode(TomTomModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(TomTomModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(TomTomModel model, {required bool decrypt}) {
    final signs = {'/': model.slash, r'\': model.backslash};
    if (!validStrokeSigns(signs.values)) {
      return const Err(
        AppException('error_stroke_signs', fields: {'field': 'slash'}),
      );
    }
    return Ok(
      TextOutput(
        (decrypt ? decodeStrokes : encodeStrokes)(model.input, _codes, signs),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(TomTomTool());
