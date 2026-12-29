/// Telegrafen mit einer Codetabelle: Text ↔ Zeichen (ARC-027).
library;

import '../../../domain/optical_telegraphs/display_code.dart';
import '../../../domain/optical_telegraphs/telegraph_book.dart';
import '../../../domain/segment_display/display_output.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/painter_scene.dart';
import '../../../src/result.dart';

/// Was ein Telegraf zeigt und wie sein Ergebnis heißt.
typedef Telegraph = ({
  String id,
  DisplayInput input,
  PainterScene Function(Set<String> lit) scene,
});

/// Text beim Verschlüsseln, Zeichen beim Entschlüsseln. Nur das Feld der
/// Richtung hat einen Wert.
String telegraphInput(FieldValues values) =>
    values.text(values.mode == 'encode' ? 'input' : 'segments');

ToolOutput telegraphSigns(
  Telegraph telegraph,
  List<Iterable<String>> displays,
) => displayOutput(
  displays,
  scene: telegraph.scene,
  name: telegraph.id,
  codes: telegraph.input.write(displays),
);

/// Liest die Zeichen und übersetzt sie mit [read] in Text.
Result<ToolOutput> telegraphText(
  Telegraph telegraph,
  String segments,
  String Function(List<Set<String>> displays) read, {
  DisplayCode? also,
}) => readDisplays(telegraph.input, segments).map(
  (displays) => displayOutput(
    displays,
    scene: telegraph.scene,
    name: telegraph.id,
    text: read(displays),
    also: also == null ? const [] : _also(telegraph.input, also, displays),
  ),
);

/// Übliche Bedeutung jedes Zeichens.
String readWith(DisplayCode code, List<Set<String>> displays) => [
  for (final display in displays)
    code.textsOf(display).lastOrNull ?? unknownDisplay,
].join();

/// Zeichen mit mehreren Bedeutungen, jedes einmal.
List<(String, String)> _also(
  DisplayInput input,
  DisplayCode code,
  List<Set<String>> displays,
) {
  final rows = <String, String>{};
  for (final display in displays) {
    final texts = code.textsOf(display);
    if (texts.length < 2) continue;
    rows[input.writeDisplay(display)] = texts.reversed.toSet().join(', ');
  }
  return [for (final MapEntry(:key, :value) in rows.entries) (key, value)];
}

/// Zeichen eines Telegrafen mit Codebuch.
ToolOutput telegraphCodes(Telegraph telegraph, List<String> codes) =>
    telegraphSigns(telegraph, displaysOf(telegraph.input, codes));

/// Liest Zeichen mit einem Codebuch. [textsOf] nennt zu einem Code alle
/// Lesarten, die übliche zuerst; die Tabelle zeigt sie je Zeichen.
Result<ToolOutput> telegraphMeanings(
  Telegraph telegraph,
  String segments,
  List<String> Function(String code) textsOf, {
  String separator = '',
}) => readDisplays(telegraph.input, segments).map((displays) {
  final codes = [
    for (final display in displays) telegraph.input.notation!.write(display),
  ];
  final texts = [
    for (final code in codes)
      switch (code == null ? const <String>[] : textsOf(code)) {
        [] => const [unknownDisplay],
        final texts => texts,
      },
  ];
  return displayOutput(
    displays,
    scene: telegraph.scene,
    name: telegraph.id,
    text: texts.map((t) => t.first).join(separator),
    also: [
      for (final (i, display) in displays.indexed)
        (
          codes[i] ?? telegraph.input.writeDisplay(display),
          texts[i].join(' / '),
        ),
    ],
    alsoKey: 'display.meanings',
  );
});
