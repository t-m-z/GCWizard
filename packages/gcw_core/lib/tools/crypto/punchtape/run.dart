/// Lochstreifen der Fernschreiber: das Tool.
library;

import '../../../domain/segment_display/display_output.dart';
import '../../../domain/teletypewriter/codec.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/tape.dart';
import 'model.dart';

final class PunchtapeTool extends CodecTool<PunchtapeModel>
    implements HasDisplayInput {
  const PunchtapeTool();

  @override
  ToolDefinition get definition => punchtapeDefinition;

  @override
  PunchtapeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      code: values.choice('code'),
      input: values.text(encode ? 'input' : 'tape'),
      mirrored: encode && values.flag('mirrored'),
      decimal: !encode && values.choice('base') == punchtapeDecimal,
      figures: !encode && values.flag('figures'),
    );
  }

  @override
  DisplayInput displayInput(Map<String, Object?> values) => tapeInput(
    values['code'] as String? ?? 'baudot_1888',
    decimal: values['base'] == punchtapeDecimal,
  );

  @override
  Result<ToolOutput> encode(PunchtapeModel model, RunContext ctx) {
    final PunchtapeModel(:code, :mirrored) = model;
    final values = encodeTeletypewriter(model.input, code);
    final rows = [
      for (final value in values)
        mirrored ? mirrorRow(tapeRow(value, code), code) : tapeRow(value, code),
    ];
    return Ok(
      _output(rows, model, [
        ('punchtape.decimal', values.join(' ')),
        (
          'punchtape.binary',
          [
            for (final row in rows)
              writeRow(tapeValue(row, code), code, decimal: false),
          ].join(' '),
        ),
      ]),
    );
  }

  @override
  Result<ToolOutput> decode(PunchtapeModel model, RunContext ctx) {
    final PunchtapeModel(:code, :figures) = model;
    String text(Iterable<int> values) =>
        decodeTeletypewriter(values, code, figuresOnly: figures);
    return readDisplays(
      tapeInput(code, decimal: model.decimal),
      model.input,
      field: 'tape',
    ).map(
      (rows) => _output(rows, model, [
        ('result', text(rows.map((row) => tapeValue(row, code)))),
        for (final (labelKey, holes) in otherOrders(code))
          (labelKey, text(rows.map((row) => readRow(row, code, holes)))),
      ]),
    );
  }

  ToolOutput _output(
    List<Set<String>> rows,
    PunchtapeModel model,
    List<(String labelKey, String text)> texts,
  ) => rows.isEmpty
      ? const TextOutput('')
      : SectionsOutput([
          for (final (labelKey, text) in texts)
            (labelKey: labelKey, output: TextOutput(text)),
          (
            labelKey: 'punchtape.strip',
            output: SceneOutput(
              [tapeStrip(rows, model.code, mirrored: model.mirrored)],
              name: definition.id,
              display: '',
              large: true,
            ),
          ),
        ]);
}

ToolEntry createEntry() => const ToolEntry(PunchtapeTool());
