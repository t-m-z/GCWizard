/// Abaddon-Code: das Tool.
library;

import '../../../domain/ciphers/abaddon.dart';
import '../../../src/fields.dart';
import '../../../src/key_pad.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AbaddonTool extends CodecTool<AbaddonModel> implements HasKeyPad {
  const AbaddonTool();

  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? KeyPad([
          padKeys([values['yen'], values['my'], values['thorn']]),
        ])
      : null;

  @override
  ToolDefinition get definition => abaddonDefinition;

  @override
  AbaddonModel create(FieldValues values) => AbaddonModel(
    values.text('input'),
    yen: values.text('yen'),
    my: values.text('my'),
    thorn: values.text('thorn'),
  );

  @override
  Result<ToolOutput> encode(AbaddonModel model, RunContext ctx) =>
      _run(model, encodeAbaddon);

  @override
  Result<ToolOutput> decode(AbaddonModel model, RunContext ctx) =>
      _run(model, decodeAbaddon);

  static Result<ToolOutput> _run(
    AbaddonModel model,
    String Function(String input, {String yen, String my, String thorn})
    translate,
  ) {
    for (final (field, char) in [
      ('yen', model.yen),
      ('my', model.my),
      ('thorn', model.thorn),
    ]) {
      if (char.length != 1) {
        return Err(
          AppException('error_abaddon_character', fields: {'field': field}),
        );
      }
    }
    return Ok(
      TextOutput(
        translate(
          model.input,
          yen: model.yen,
          my: model.my,
          thorn: model.thorn,
        ),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AbaddonTool());
