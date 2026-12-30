/// Trägt Datei und Lua-Code einer Cartridge zusammen.
library;

import 'dart:typed_data';

import '../lua_decompiler/decompile.dart';
import 'cartridge.dart';
import 'cartridge_code.dart';
import 'cartridge_file.dart';
import 'lua_values.dart';
import 'urwigo.dart';

const _letters = 'abcdefghijklmnopqrstuvwxyz';
const _digits = '0123456789';

/// So lang dürfen Antworten sein, die zu einem Hash gesucht werden.
const _maxAnswerLength = 8;

/// Der Inhalt von [bytes]. Wirft eine [FormatException], wenn das keine
/// Cartridge ist. Lässt sich nur der Lua-Code nicht lesen, bleibt der Rest und
/// [CartridgeContent.problem] nennt den Grund.
Future<CartridgeContent> readCartridge(
  Uint8List bytes,
  Future<void> Function() checkpoint,
) async {
  final file = CartridgeFile.read(bytes);
  var lua = '';
  String? problem;
  CartridgeCode? code;
  final object = file.objects.firstOrNull;
  if (object != null && object.length > 0) {
    await checkpoint();
    try {
      lua = decompileLua(
        Uint8List.sublistView(
          bytes,
          object.offset,
          object.offset + object.length,
        ),
      );
      await checkpoint();
      code = CartridgeCode.read(lua);
      if (!code.isComplete) problem = 'wherigo.problem_code';
    } on FormatException {
      problem = lua.isEmpty ? 'wherigo.problem_lua' : 'wherigo.problem_code';
    }
  } else {
    problem = 'wherigo.problem_lua';
  }
  await checkpoint();
  final sections = {
    for (final section in CartridgeSection.values)
      section: code?.sections[section] ?? const <CartridgeEntry>[],
  };
  sections[CartridgeSection.media] = _media(
    file,
    sections[CartridgeSection.media]!,
  );
  sections[CartridgeSection.inputs] = [
    for (final input in sections[CartridgeSection.inputs]!)
      await _solved(input, checkpoint),
  ];
  return CartridgeContent(
    rows: _rows(file, code),
    details: _details(file, code),
    start: file.latitude.abs() <= 90 && file.longitude.abs() <= 180
        ? (latitude: file.latitude, longitude: file.longitude)
        : null,
    sections: sections,
    size: bytes.length,
    bytecode: object == null || object.length == 0
        ? null
        : (offset: object.offset, length: object.length),
    lua: lua,
    readableLua: code?.readable ?? lua,
    problem: problem,
  );
}

List<CartridgeRow> _filled(List<(String, String)> rows) => [
  for (final (name, value) in rows)
    if (value.isNotEmpty) (name: name, value: value),
];

List<CartridgeRow> _rows(CartridgeFile file, CartridgeCode? code) => _filled([
  ('name', file.name.isEmpty ? code?.name ?? '' : file.name),
  ('description', gameText(file.description)),
  ('start', gameText(file.startDescription)),
  ('cartridge_type', file.type),
  ('author', file.author),
  ('company', file.company),
  ('version', file.cartridgeVersion),
  ('created', '${file.created}'.replaceFirst('.000Z', '')),
  ('player', file.player),
  // Zum Freischalten im Netz zählen nur die ersten 15 Zeichen.
  (
    'completion_code',
    file.completionCode.length > 15
        ? file.completionCode.substring(0, 15)
        : file.completionCode,
  ),
]);

List<CartridgeRow> _details(CartridgeFile file, CartridgeCode? code) => [
  ..._filled([
    ('altitude', '${file.altitude}'),
    ('format', file.version),
    ('guid', file.guid.isEmpty ? code?.guid ?? '' : file.guid),
    ('player_id', '${file.playerId}'),
    if (file.completionCode.length > 15)
      ('completion_code_full', file.completionCode),
    ('device', file.device),
    ('splash_screen', '${file.splashScreen ?? ''}'),
    ('splash_icon', '${file.icon ?? ''}'),
    ('builder', code?.builder ?? ''),
  ]),
  ...?code?.details,
];

/// Verbindet die Medien aus dem Lua-Code mit den Dateien der Cartridge. Beide
/// stehen in derselben Reihenfolge: Das erste Medium ist Objekt 1.
List<CartridgeEntry> _media(CartridgeFile file, List<CartridgeEntry> code) {
  final objects = {
    for (final object in file.objects.skip(1)) object.id: object,
  };
  final ids = {for (var i = 1; i <= code.length; i++) i, ...objects.keys};
  return [
    for (final id in ids)
      () {
        final entry = id <= code.length && id > 0 ? code[id - 1] : null;
        final object = objects[id];
        final type = object == null || object.length == 0
            ? ''
            : cartridgeMediaTypes[object.type] ?? '';
        return CartridgeEntry(
          lua: entry?.lua ?? '',
          name: entry?.name ?? '',
          rows: entry?.rows ?? const [],
          details: [(name: 'number', value: '$id'), ...?entry?.details],
          object: (
            offset: object?.offset ?? 0,
            length: object?.length ?? 0,
            type: type,
          ),
        );
      }(),
  ];
}

/// Sucht zu den Hashwerten der Antworten passende Antworten: bei Fragen mit
/// Auswahl darunter, sonst die kürzesten aus Buchstaben und aus Ziffern.
Future<CartridgeEntry> _solved(
  CartridgeEntry input,
  Future<void> Function() checkpoint,
) async {
  if (input.answers.every((answer) => answer.hashes.isEmpty)) return input;
  final choices = input.rows
      .where((row) => row.name == 'choices')
      .expand((row) => row.value.split('\n'));
  final answers = <CartridgeAnswer>[];
  for (final answer in input.answers) {
    final hashes = <({int hash, List<String> matches})>[];
    for (final (:hash, matches: _) in answer.hashes) {
      final chosen = choices.where((c) => urwigoHash(c) == hash).toList();
      hashes.add((
        hash: hash,
        matches: chosen.isNotEmpty
            ? chosen
            : [
                ?await findUrwigoAnswer(
                  hash,
                  _letters,
                  _maxAnswerLength,
                  checkpoint,
                ),
                ?await findUrwigoAnswer(
                  hash,
                  _digits,
                  _maxAnswerLength,
                  checkpoint,
                ),
              ],
      ));
    }
    answers.add(
      CartridgeAnswer(
        kind: answer.kind,
        texts: answer.texts,
        hashes: hashes,
        steps: answer.steps,
      ),
    );
  }
  return CartridgeEntry(
    lua: input.lua,
    name: input.name,
    rows: input.rows,
    details: input.details,
    center: input.center,
    media: input.media,
    answers: answers,
  );
}
