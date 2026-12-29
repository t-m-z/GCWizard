/// Wettersymbole auf Wetterkarten: das Tool.
library;

import 'dart:typed_data';

import '../../../src/symbol_table.dart' show readSymbolImages;
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class WeathersymbolsTool extends CalcTool<WeathersymbolsModel> {
  const WeathersymbolsTool();

  @override
  ToolDefinition get definition => weathersymbolsDefinition;

  @override
  WeathersymbolsModel create(FieldValues values) =>
      (show: values.choice('show'));

  @override
  Future<Result<ToolOutput>> run(
    WeathersymbolsModel model,
    RunContext ctx,
  ) async {
    final show = model.show;
    final Map<String, Uint8List> images;
    try {
      images = readSymbolImages(
        // Dieselben Bilder wie in der Symboltabelle.
        await ctx.assets!.loadBytes(
          'lib/tools/symbol_tables/weather_$show/assets/weather_$show.zip',
        ),
      );
    } on Object {
      // Bewusst breit: App und Dateisystem melden eine fehlende Datei mit
      // verschiedenen Klassen.
      return const Err(
        AppException('error_weathersymbols_asset', kind: ErrorKind.io),
      );
    }
    final byNumber = {
      for (final MapEntry(key: file, value: image) in images.entries)
        file.split('.').first: image,
    };
    final numbers = byNumber.keys.toList()..sort();
    return Ok(
      TableOutput(
        const ['weathersymbols.symbol', 'weathersymbols.meaning'],
        [
          for (final number in numbers)
            [number, 'weathersymbols.${show}_${int.parse(number)}'],
        ],
        translatedColumns: const {1},
        images: byNumber,
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(WeathersymbolsTool());
