/// Ergebnis von Tools, die Zeichen als Segmente, Klappen oder Arme zeigen.
library;

import '../../src/display_input.dart';
import '../../src/output.dart';
import '../../src/painter_scene.dart';
import '../../src/result.dart';

/// Text, Schreibweise und Bilder. [text] fehlt beim Verschlüsseln, [codes] beim
/// Entschlüsseln. [also] nennt zu einem Zeichen weitere Bedeutungen oder, mit
/// eigener Überschrift [alsoKey], die Bedeutung jedes Zeichens.
ToolOutput displayOutput(
  Iterable<Iterable<String>> displays, {
  required PainterScene Function(Set<String> lit) scene,
  required String name,
  String? text,
  String? codes,
  List<(String, String)> also = const [],
  String alsoKey = 'display.also',
}) {
  if (displays.isEmpty) return const TextOutput('');
  return SectionsOutput([
    if (text != null) (labelKey: 'result', output: TextOutput(text)),
    if (codes != null) (labelKey: 'display.codes', output: TextOutput(codes)),
    (
      labelKey: 'display.signs',
      output: SceneOutput(
        [for (final display in displays) scene(display.toSet())],
        name: name,
        display: text ?? codes ?? '',
      ),
    ),
    if (also.isNotEmpty)
      (
        labelKey: alsoKey,
        output: TableOutput(
          const ['display.sign', 'display.meanings'],
          [
            for (final (sign, meanings) in also) [sign, meanings],
          ],
        ),
      ),
  ]);
}

/// Liest ein Feld mit [input]; ein unlesbares Zeichen ist ein Fehler am Feld.
Result<List<Set<String>>> readDisplays(
  DisplayInput input,
  String text, {
  String field = 'segments',
}) {
  final (:displays, :unreadable) = input.read(text);
  if (unreadable == null) return Ok(displays);
  if (input.notation case final notation?) {
    return Err(
      AppException(
        'error_display_code',
        fields: {
          'field': field,
          'sign': unreadable,
          'example': notation.example,
        },
      ),
    );
  }
  return Err(
    AppException(
      'error_display_unreadable',
      fields: {
        'field': field,
        'sign': unreadable,
        'segments': input.segments.join(' '),
      },
    ),
  );
}
