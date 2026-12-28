/// Schachbrett-Bild: ein `CalcTool`, das ein **Bild** liefert.
///
/// - Die Ausgabe ist `BinaryOutput` (Bytes + MIME), nie ein Widget (OUT-006).
/// - `openActions` bietet „In Hex-Dump öffnen“ an. Das Tool gibt die Datei als
///   `FileValue` in die Aktion; der Rahmen legt sie im Speicher des Tabs ab und
///   übergibt dem Ziel nur einen `AssetRef` (NAV-029). Das Tool importiert das
///   Ziel-Tool nicht (TOOL-051).
library;

import 'dart:typed_data';

import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';
import 'png.dart';

final class CheckerImageTool extends CalcTool<CheckerImageModel> {
  const CheckerImageTool();

  @override
  ToolDefinition get definition => checkerImageDefinition;

  @override
  CheckerImageModel create(FieldValues values) =>
      CheckerImageModel(values.integer('cells'), values.integer('scale'));

  @override
  Result<ToolOutput> run(CheckerImageModel model, RunContext ctx) {
    final size = model.cells * model.scale;
    final pixels = Uint8List(size * size);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final dark = ((x ~/ model.scale) + (y ~/ model.scale)).isOdd;
        pixels[y * size + x] = dark ? 0x20 : 0xe0;
      }
    }
    return Ok(
      BinaryOutput(
        encodeGrayPng(size, size, pixels),
        mime: 'image/png',
        name: 'checker-${model.cells}x${model.cells}.png',
      ),
    );
  }

  @override
  List<OpenToolAction> openActions(
    CheckerImageModel model,
    ToolOutput output,
  ) => [
    if (output is BinaryOutput)
      OpenToolAction('hex_dump', {'file': output.toFile()}),
  ];
}

ToolEntry createEntry() => const ToolEntry(CheckerImageTool());
