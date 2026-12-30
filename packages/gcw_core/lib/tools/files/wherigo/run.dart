/// Wherigo-Cartridge auswerten: das Tool.
///
/// Die Auswertung steht in `domain/wherigo/`, die Anzeige in der eigenen View.
library;

import '../../../domain/wherigo/cartridge_content.dart';
import '../../../domain/wherigo/cartridge_file.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class WherigoTool extends CalcTool<WherigoModel> {
  const WherigoTool();

  @override
  ToolDefinition get definition => wherigoDefinition;

  @override
  WherigoModel create(FieldValues values) => (file: values.file('file'));

  @override
  Future<Result<ToolOutput>> run(WherigoModel model, RunContext ctx) async {
    if (!CartridgeFile.isCartridge(model.file.bytes)) return _error('type');
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    try {
      final content = await readCartridge(model.file.bytes, ctx.checkpoint);
      return Ok(
        CustomOutput(
          kind: 'wherigo',
          data: content.toJson(),
          display: content.rows
              .where((row) => row.name == 'name')
              .map((row) => row.value)
              .firstOrNull,
        ),
      );
    } on FormatException {
      return _error('damaged');
    }
  }

  Err<ToolOutput> _error(String name) =>
      Err(AppException('error_wherigo_$name', fields: const {'field': 'file'}));
}

ToolEntry createEntry() => const ToolEntry(WherigoTool());
