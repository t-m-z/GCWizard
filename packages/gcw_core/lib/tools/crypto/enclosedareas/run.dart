/// Eingeschlossene Flächen: Löcher in Buchstaben und Ziffern zählen: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EnclosedAreasTool extends CalcTool<EnclosedAreasModel> {
  const EnclosedAreasTool();

  @override
  ToolDefinition get definition => enclosedAreasDefinition;

  @override
  EnclosedAreasModel create(FieldValues values) => (
    input: values.text('input'),
    closedFour: values.flag('closed_four'),
    onlyDigits: values.flag('only_digits'),
  );

  @override
  Result<ToolOutput> run(EnclosedAreasModel model, RunContext ctx) => Ok(
    TextOutput(
      [
        for (final block in model.input.split(
          RegExp(model.onlyDigits ? '[^0-9]+' : r'\s+'),
        ))
          if (block.isNotEmpty)
            block.split('').fold(0, (sum, char) => sum + _areas(char, model)),
      ].join(' '),
    ),
  );

  /// Buchstaben mit einem Akzent, der hier fehlt, zählen wie ohne ihn.
  static int _areas(String char, EnclosedAreasModel model) {
    if (char == '4') return model.closedFour ? 1 : 0;
    if (_two.contains(char)) return 2;
    if (_one.contains(char)) return 1;
    if (_none.contains(char)) return 0;
    final plain = stripDiacritics(char);
    return plain == char
        ? 0
        : plain.split('').fold(0, (sum, c) => sum + _areas(c, model));
  }

  static const _none = '¤º';

  /// Das kleine g hat nur in manchen Schriften zwei.
  static const _one =
      '069Œ'
      'ADOPQRÄÁÀĄÂÃÆĂĎÐÖÓÔÒÕŔŘŮÞabde'
      'gopqäáąâàãăðďđêęéëèöóôòõůþ#°§@';
  static const _two = '8BÅØåæø%&';
}

ToolEntry createEntry() => const ToolEntry(EnclosedAreasTool());
