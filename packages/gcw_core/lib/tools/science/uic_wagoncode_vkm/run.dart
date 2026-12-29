/// Halterkürzel (VKM) suchen: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Kürzel, Halter und Land, Liste 168 vom März 2024.
const vkmPath = 'lib/tools/science/uic_wagoncode_vkm/assets/vkm.tsv';

final class UicWagoncodeVkmTool extends CalcTool<UicWagoncodeVkmModel> {
  const UicWagoncodeVkmTool();

  @override
  ToolDefinition get definition => uicWagoncodeVkmDefinition;

  @override
  UicWagoncodeVkmModel create(FieldValues values) =>
      (search: values.text('search'));

  @override
  Future<Result<ToolOutput>> run(
    UicWagoncodeVkmModel model,
    RunContext ctx,
  ) async {
    final String list;
    try {
      list = await ctx.assets!.loadString(vkmPath);
    } on Object {
      // Bewusst breit: App und Dateisystem melden eine fehlende Datei mit
      // verschiedenen Klassen.
      return const Err(AppException('error_uic_asset', kind: ErrorKind.io));
    }
    final search = _folded(model.search);
    final byCode = <List<String>>[], byName = <List<String>>[];
    for (final line in list.split(RegExp(r'\r?\n'))) {
      if (line.split('\t') case [final code, final name, _] && final row) {
        if (_folded(code).startsWith(search)) {
          byCode.add(row);
        } else if (_folded(name).contains(search)) {
          byName.add(row);
        }
      }
    }
    if (byCode.isEmpty && byName.isEmpty) {
      return const Err(
        AppException('error_uic_keeper', fields: {'field': 'search'}),
      );
    }
    return Ok(
      TableOutput(
        const [
          'uic_wagoncode_vkm.vkm',
          'uic_wagoncode_vkm.name',
          'uic.country',
        ],
        [...byCode, ...byName],
      ),
    );
  }

  static String _folded(String text) =>
      stripDiacritics(text.trim().toLowerCase());
}

ToolEntry createEntry() => const ToolEntry(UicWagoncodeVkmTool());
