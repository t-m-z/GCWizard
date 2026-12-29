/// Flughäfen nach Code oder Namen suchen: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// IATA, ICAO, Name und Ort, sortiert nach IATA.
const airportsPath = 'lib/tools/science/iataicao/assets/airports.tsv';

final class IataicaoTool extends CalcTool<IataicaoModel> {
  const IataicaoTool();

  @override
  ToolDefinition get definition => iataicaoDefinition;

  @override
  IataicaoModel create(FieldValues values) =>
      (search: values.text('search'), by: values.choice('by'));

  @override
  Future<Result<ToolOutput>> run(IataicaoModel model, RunContext ctx) async {
    final search = _folded(model.search);
    if (search.length < 2) {
      return const Err(
        AppException('error_iataicao_short', fields: {'field': 'search'}),
      );
    }
    final String list;
    try {
      list = await ctx.assets!.loadString(airportsPath);
    } on Object {
      // Bewusst breit: App und Dateisystem melden eine fehlende Datei mit
      // verschiedenen Klassen.
      return const Err(
        AppException('error_iataicao_asset', kind: ErrorKind.io),
      );
    }
    final byIata = <List<String>>[],
        byIcao = <List<String>>[],
        byName = <List<String>>[];
    for (final line in list.split(RegExp(r'\r?\n'))) {
      if (line.split('\t') case [
        final iata,
        final icao,
        final name,
        final place,
      ]) {
        final codes = [iata, icao].where((c) => c.isNotEmpty).join(' / ');
        final row = [codes, '$name, $place'];
        if (model.by != 'name' && iata.toLowerCase().startsWith(search)) {
          byIata.add(row);
        } else if (model.by != 'name' &&
            icao.toLowerCase().startsWith(search)) {
          byIcao.add(row);
        } else if (model.by != 'code' && _folded(row.last).contains(search)) {
          byName.add(row);
        }
      }
    }
    for (final rows in [byIcao, byName]) {
      rows.sort((a, b) => a.last.compareTo(b.last));
    }
    if (byIata.isEmpty && byIcao.isEmpty && byName.isEmpty) {
      return const Err(
        AppException('error_iataicao_nothing', fields: {'field': 'search'}),
      );
    }
    return Ok(
      TableOutput(
        const ['iataicao.codes', 'iataicao.airport'],
        [...byIata, ...byIcao, ...byName],
      ),
    );
  }

  static String _folded(String text) =>
      stripDiacritics(text.trim().toLowerCase());
}

ToolEntry createEntry() => const ToolEntry(IataicaoTool());
