/// Koordinatenformat: Parsen über die Formatliste (TL-116–119, EXT-022).
///
/// Das Tool kennt kein einziges Format beim Namen. Es fragt die generierte
/// Liste `coordinateFormats` – ein neues Format ändert diese Datei nicht.
library;

import '../../../format_registry.g.dart';
import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordinateFormatTool extends CalcTool<CoordinateModel> {
  const CoordinateFormatTool();

  @override
  ToolDefinition get definition => coordinateFormatDefinition;

  /// `values.format` ist schon geprüft: Es ist ein bekannter Format-Schlüssel.
  @override
  CoordinateModel create(FieldValues values) => CoordinateModel(
    formatKey: values.format,
    input: values.text('input'),
    subtype: values.subtype,
  );

  @override
  Result<ToolOutput> run(CoordinateModel model, RunContext ctx) {
    // `!` ist hier sicher: `validateValues` hat den Schlüssel geprüft.
    final format = coordinateFormats.firstWhere(
      (f) => f.key == model.formatKey,
    );
    final parsed = parseCoordinate(format, model.input.trim());
    if (parsed == null) {
      return const Err(
        AppException('error_coordinate_invalid', fields: {'field': 'input'}),
      );
    }
    final (lat, lon) = parsed; // Record-Destrukturierung
    return Ok(TextOutput(format.format(lat, lon)));
  }
}

ToolEntry createEntry() => const ToolEntry(CoordinateFormatTool());
