/// Multitool: alle gewählten Decoder laufen über dieselbe Eingabe (EXT-016).
///
/// Unbekannte Decoder-IDs kommen hier nie an: Der Kern prüft sie gegen die
/// Optionen des `MultiFieldKind` (`error_choice_unknown`).
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'members.dart';
import 'model.dart';

final class MultiTool extends CalcTool<MultiToolModel> {
  const MultiTool();

  @override
  ToolDefinition get definition => multiToolDefinition;

  @override
  MultiToolModel create(FieldValues values) => MultiToolModel(
    decoders: values.choices('decoders'),
    input: values.text('input'),
  );

  @override
  Result<ToolOutput> run(MultiToolModel model, RunContext ctx) {
    final buffer = StringBuffer();
    for (final id in model.decoders) {
      // `!` ist sicher: Der Konsistenztest garantiert eine Funktion je Option.
      buffer.writeln('$id: ${multiToolDecoders[id]!(model.input)}');
    }
    return Ok(TextOutput(buffer.toString().trimRight()));
  }
}

ToolEntry createEntry() => const ToolEntry(MultiTool());
