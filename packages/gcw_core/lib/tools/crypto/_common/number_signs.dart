/// Zahlensysteme mit eigenen Zeichen: Zahl ↔ Zeichen, je Stelle eines (ARC-027).
library;

import '../../../domain/segment_display/display_output.dart';
import '../../../domain/whole_numbers/whole_numbers.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';

/// Ein Zahlensystem zur Basis [base]. [scene] zeigt ein Zeichen im Ergebnis,
/// [signOf] zeichnet eine Ziffer, [valueOf]
/// zählt die gesetzten Striche und Punkte.
typedef NumberSigns = ({
  int base,
  DisplayInput input,
  PainterScene Function(Set<String> lit) scene,
  Set<String> Function(int digit) signOf,
  int Function(Set<String> lit) valueOf,
});

/// Die ersten [count] Segmente aus [segments].
Iterable<String> firstSegments(String segments, int count) =>
    segments.split('').take(count);

/// Zahl oder Zeichen, je nach Richtung.
String numberSignsInput(FieldValues values) =>
    values.text(values.mode == 'encode' ? 'number' : 'segments');

ToolOutput signsOutput(
  String id,
  NumberSigns signs,
  List<int> digits, {
  BigInt? value,
  List<({String labelKey, ToolOutput output})> more = const [],
}) => SectionsOutput([
  if (value != null) (labelKey: 'result', output: TextOutput('$value')),
  (
    labelKey: 'display.signs',
    output: SceneOutput(
      [for (final digit in digits) signs.scene(signs.signOf(digit))],
      name: id,
      display: digits.join(' '),
    ),
  ),
  (labelKey: 'number_signs.digits', output: TextOutput(digits.join(' '))),
  ...more,
]);

/// Ein Tool für ein solches Zahlensystem.
mixin NumberSignsTool on CodecTool<String> implements HasDisplayInput {
  NumberSigns get signs;

  /// Weitere Abschnitte zu den Ziffern.
  List<({String labelKey, ToolOutput output})> more(List<int> digits) =>
      const [];

  @override
  String create(FieldValues values) => numberSignsInput(values);

  @override
  DisplayInput displayInput(Map<String, Object?> values) => signs.input;

  @override
  Result<ToolOutput> encode(String model, RunContext ctx) =>
      wholeNumber(model, 'number', min: BigInt.zero).map((number) {
        final digits = digitsOf(number, signs.base);
        return signsOutput(definition.id, signs, digits, more: more(digits));
      });

  @override
  Result<ToolOutput> decode(String model, RunContext ctx) =>
      readDisplays(signs.input, model).map((displays) {
        if (displays.isEmpty) return const TextOutput('');
        final digits = [for (final display in displays) signs.valueOf(display)];
        final value = digits.fold(
          BigInt.zero,
          (sum, digit) => sum * BigInt.from(signs.base) + BigInt.from(digit),
        );
        return signsOutput(
          definition.id,
          signs,
          digits,
          value: value,
          more: more(digits),
        );
      });
}

/// Die Stellen von [number] zur Basis [base], die höchste zuerst.
List<int> digitsOf(BigInt number, int base) {
  final divisor = BigInt.from(base);
  final digits = <int>[];
  for (var rest = number; rest > BigInt.zero; rest ~/= divisor) {
    digits.add((rest % divisor).toInt());
  }
  return digits.isEmpty ? [0] : digits.reversed.toList();
}
