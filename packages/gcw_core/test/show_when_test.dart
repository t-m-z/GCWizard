// Felder mit Bedingung (`FieldSpec.when`): gültig beschrieben, und ohne Folgen,
// solange die Bedingung nicht passt.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Werte, die das gesteuerte Feld annehmen kann.
Set<Object>? _optionsOf(FieldKind kind) => switch (kind) {
  ChoiceFieldKind(:final options) => {for (final o in options) o.id},
  AlphabetFieldKind(:final custom) => {
    for (final alphabet in alphabets) alphabet.key,
    if (custom) customAlphabet,
  },
  FlagFieldKind() => {true, false},
  _ => null,
};

/// Andere gültige Werte als der Startwert.
List<Object> _others(FieldSpec field) => switch (field.kind) {
  TextFieldKind() => ['7', 'abc'],
  IntegerFieldKind(:final min, :final max) => [min ?? -9, max ?? 9],
  DecimalFieldKind() => [-3.0, 7.5],
  FlagFieldKind() => [field.defaultValue != true],
  ChoiceFieldKind(:final options) => [options.first.id, options.last.id],
  CoordinateFieldKind() => ['N 10 0.0 E 20 0.0', 'kein Ort'],
  UnitFieldKind(:final category) => [
    for (final info in unitCategories)
      if (info.key == category) ...[info.units.first.key, info.units.last.key],
  ],
  _ => fail('${field.id}: Feldart ohne Beispielwerte'),
};

String _text(ToolOutput output) => switch (output) {
  SectionsOutput(:final sections) => [
    for (final s in sections) '${s.labelKey}: ${_text(s.output)}',
  ].join('\n'),
  BinaryOutput(:final bytes) => '$bytes',
  SceneOutput(:final scenes, :final display) =>
    '$display ${[for (final s in scenes) '${s.width} ${s.height} ${s.shapes.length}']}',
  _ => output.display,
};

String _show(RunEvent event) => switch (event) {
  RunDone(:final output) => _text(output),
  RunError(:final error) => '${error.code} ${error.fields}',
  _ => fail('$event'),
};

/// Eingaben, mit denen möglichst viele Tools wirklich rechnen.
const _inputs = {
  'verbal_arithmetic': {'equations': 'AB + AB = CD'},
  'binary2image': {'input': '0101 1100 0011 1010'},
  'burrowswheeler': {'input': 'BNNAAA', 'symbol': 'N'},
  'triangle_euclidic': {'point_a': '0 0', 'point_b': '4 0', 'point_c': '0 3'},
  'bundeswehr_talkingboard_auth': {'call_sign': 'DELTA', 'sign_letter': 'D'},
  'randomizer_coords': {'second': 'N 49 0.0 E 9 0.0'},
  'numeralbases': {'input': 'FF'},
};

void main() {
  final conditional = {
    for (final d in toolDefinitions)
      if (d.body.fields.where((f) => f.when != null).toList() case final fields
          when fields.isNotEmpty)
        d: fields,
  };

  test('Bedingungen sind gültig', () {
    expect(conditional, hasLength(greaterThan(20)));
    for (final MapEntry(key: tool, value: fields) in conditional.entries) {
      final ids = [for (final f in tool.body.fields) f.id];
      for (final field in fields) {
        final when = field.when!, at = '${tool.id}.${field.id}';
        expect(field.defaultValue, isNotNull, reason: '$at: Startwert');
        final control = tool.body.fields.firstWhere((f) => f.id == when.field);
        expect(
          ids.indexOf(when.field),
          lessThan(ids.indexOf(field.id)),
          reason: '$at: Das steuernde Feld steht davor.',
        );
        expect(control.when, isNull, reason: '$at: keine Ketten');
        final options = _optionsOf(control.kind)!;
        expect(options, containsAll(when.values), reason: at);
        expect(when.values.length, lessThan(options.length), reason: at);
      }
    }
  });

  for (final MapEntry(key: tool, value: fields) in conditional.entries) {
    test('${tool.id}: Ausgeblendete Felder zählen nicht', () async {
      for (final mode in tool.codec ? ['encode', 'decode'] : [null]) {
        final active = tool.body.fields.where((f) => f.activeIn(mode));
        final base = <String, Object?>{
          modeKey: ?mode,
          for (final f in active)
            f.id:
                ?f.defaultValue ??
                switch (f.kind) {
                  TextFieldKind() || BoardFieldKind() => 'HALLO',
                  SeedFieldKind(long: true) => '0' * 32,
                  SeedFieldKind() => 1,
                  CoordinateFieldKind() => 'N 50 0.0 E 8 0.0',
                  _ => null,
                },
          for (final MapEntry(:key, :value)
              in (_inputs[tool.id] ?? const {}).entries)
            if (active.any((f) => f.id == key)) key: value,
        };
        for (final field in fields.where((f) => f.activeIn(mode))) {
          final when = field.when!;
          final control = active.firstWhere((f) => f.id == when.field);
          for (final value in _optionsOf(
            control.kind,
          )!.difference(when.values)) {
            // So rechnet die App: ohne das Feld.
            final values = {...base, control.id: value}..remove(field.id);
            final expected = _show(await runTool(tool.id, values));
            for (final other in _others(field)) {
              expect(
                _show(await runTool(tool.id, {...values, field.id: other})),
                expected,
                reason: '$mode ${control.id}=$value ${field.id}=$other',
              );
            }
          }
        }
      }
    });
  }
}
