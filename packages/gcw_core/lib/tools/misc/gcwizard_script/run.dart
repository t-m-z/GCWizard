/// GCWizard Script: das Tool. Es führt das Skript in einem Zug aus. Fehlt ein
/// Wert für `INPUT` oder eine Datei, nennt das Ergebnis, worauf es wartet; die
/// View fragt danach und beginnt von vorn.
library;

import 'dart:typed_data';

import '../../../domain/files/file_type.dart';
import '../../../domain/gcwizard_script/interpreter.dart';
import '../../../domain/gcwizard_script/tokens.dart';
import '../../../src/coordinate.dart';
import '../../../src/fields.dart';
import '../../../src/map_scene.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Wegpunkte zeigt die Karte höchstens.
const _maxMapPoints = 1000;

/// Länger zeigt die Tabelle den Wert einer Variablen nicht.
const _maxValue = 200;

final class GCWizardScriptTool extends CalcTool<GCWizardScriptModel> {
  const GCWizardScriptTool();

  @override
  ToolDefinition get definition => gcwizardScriptDefinition;

  @override
  GCWizardScriptModel create(FieldValues values) => (
    script: values.text('script'),
    input: values.text('input'),
    file: values.optionalFile('file'),
    start: values.optionalCoordinate('location'),
    now: values.dateTime('date'),
    seed: values.integer('seed'),
  );

  @override
  Future<Result<ToolOutput>> run(
    GCWizardScriptModel model,
    RunContext ctx,
  ) async {
    final start = model.start?.read() ?? const Ok(Coordinate(0, 0));
    if (start case Err(:final error)) return Err(error);
    final result = await runScript(
      model.script,
      ctx,
      input: model.input,
      file: model.file?.bytes,
      start: (start as Ok<Coordinate>).value,
      seed: model.seed,
      now: model.now,
    );
    final ScriptResult(:state, :error, :waitsFor) = result;
    final text = result.text.trimRight();
    final waypoints = state.waypoints;
    final values = state.values;
    final sections = <({String labelKey, ToolOutput output})>[
      if (state.drawing.visible)
        (
          labelKey: 'gcwizard_script.drawing',
          output: SceneOutput(
            [state.drawing.scene],
            name: 'gcwizard_script',
            display: '',
            large: true,
          ),
        ),
      if (text.isNotEmpty)
        (labelKey: 'program.output', output: TextOutput(text)),
      if (waitsFor != null)
        (
          labelKey: waitsFor == ScriptWait.input
              ? 'gcwizard_script.waiting_input'
              : 'gcwizard_script.waiting_file',
          output: TextOutput(result.prompt),
        ),
      if (error != null)
        (
          labelKey: 'program.stopped',
          output: _stopped(model.script, error, result.position),
        ),
      if (waypoints.isNotEmpty) ...[
        (
          labelKey: 'gcwizard_script.waypoints',
          output: CoordinateListOutput(waypoints),
        ),
        (
          labelKey: 'result.map',
          output: MapOutput(
            MapScene(
              points: [
                for (final (i, point) in waypoints.take(_maxMapPoints).indexed)
                  MapPoint(
                    point,
                    'gcwizard_script.waypoint',
                    role: MapPointRole.result,
                    number: i + 1,
                  ),
              ],
            ),
          ),
        ),
      ],
      for (final (i, bytes) in result.files.indexed)
        (
          labelKey: 'gcwizard_script.saved_file',
          output: switch (_typeOf(bytes)) {
            final type => BinaryOutput(
              bytes,
              mime: type.mime,
              name: 'gcwizard_script_${i + 1}.${type.extension}',
            ),
          },
        ),
      if (!result.sound.isEmpty)
        (
          labelKey: 'gcwizard_script.sound',
          output: BinaryOutput(
            result.sound.wav(),
            mime: 'audio/wav',
            name: 'gcwizard_script.wav',
          ),
        ),
      if (values.isNotEmpty)
        (
          labelKey: 'gcwizard_script.variables',
          output: TableOutput(
            const ['gcwizard_script.variable', 'gcwizard_script.value'],
            [
              for (final MapEntry(:key, :value) in values.entries)
                [key, _short('$value')],
            ],
          ),
        ),
    ];
    return Ok(
      SectionsOutput([
        if (sections.isEmpty)
          (labelKey: 'program.output', output: const TextOutput('')),
        ...sections,
      ]),
    );
  }

  /// Geschriebene Texte enden mit einer 0 und sind trotzdem Text.
  static FileType _typeOf(Uint8List bytes) {
    final type = fileTypeOf(bytes);
    if (type.extension != 'bin' || !bytes.contains(0)) return type;
    final text = fileTypeOf(
      Uint8List.fromList([
        for (final byte in bytes)
          if (byte != 0) byte,
      ]),
    );
    return text.extension == 'txt' ? text : type;
  }

  static String _short(String value) =>
      value.length > _maxValue ? '${value.substring(0, _maxValue)}…' : value;

  static ToolOutput _stopped(String script, String error, int position) {
    final (:number, :text) = lineAt(script, position);
    return TableOutput(
      const ['program.reason', 'gcwizard_script.line'],
      [
        [error, '$number: ${_short(text)}'],
      ],
      translatedColumns: const {0},
    );
  }
}

ToolEntry createEntry() => const ToolEntry(GCWizardScriptTool());
