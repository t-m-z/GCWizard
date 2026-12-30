/// Symbole in einem Bild durch Text ersetzen: das Tool.
library;

import 'dart:math';

import '../../../domain/images/image_file.dart';
import '../../../domain/substitution/breaker.dart';
import '../../../domain/substitution/quadgrams.dart';
import '../../../domain/symbol_recognition/symbol_print.dart';
import '../../../domain/symbol_recognition/symbol_split.dart';
import '../../../domain/symbol_recognition/table_prints.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/symbol_table_tool.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/groups.dart';
import 'model.dart';

/// Größere Bilder werden verkleinert. Für die Zeichen reicht das.
const _maxSide = 2000;

/// So viele passende Tabellen nennt die Suche.
const _tables = 5;

/// Steht im Text für ein Zeichen ohne Buchstaben.
const _unknown = '?';

final class SymbolReplacerTool extends CalcTool<SymbolReplacerModel> {
  const SymbolReplacerTool();

  @override
  ToolDefinition get definition => symbolReplacerDefinition;

  @override
  SymbolReplacerModel create(FieldValues values) => (
    file: values.file('file'),
    source: values.choice('source'),
    table: values.text('table').trim(),
    black: values.integer('black'),
    gap: values.integer('gap'),
    same: values.integer('same'),
    match: values.integer('match'),
    letters: values.text('letters'),
  );

  @override
  Future<Result<ToolOutput>> run(
    SymbolReplacerModel model,
    RunContext ctx,
  ) async {
    final edits = readEdits(model.letters);
    if (edits == null) return _error('letters', 'letters');
    ctx.progressIndeterminate();
    await ctx.checkpoint();
    final Picture picture;
    switch (readImage(model.file)) {
      case Ok(:final value):
        picture = fitImage(value, _maxSide);
      case Err(:final error):
        return Err(error);
    }
    await ctx.checkpoint();
    final brightness = Brightness.of(picture);
    final lines = await splitSymbols(
      brightness,
      black: model.black * 255 ~/ 100,
      gap: model.gap,
      ctx: ctx,
    );
    if (lines == null) return _error('noise', 'black');
    if (lines.isEmpty) return _error('empty', 'black');
    final boxes = [for (final line in lines) ...line];
    final prints = [for (final box in boxes) SymbolPrint.of(brightness, box)];
    var groups = await groupSymbols(prints, model.same, ctx);

    String? table;
    var ranking = const <({String key, double similarity})>[];
    switch (model.source) {
      case 'hand':
        break;
      case 'search' || 'table':
        if (model.source == 'table' && model.table.isEmpty) {
          return _error('table', 'table');
        }
        final tables = await loadTablePrints(
          ctx.assets,
          only: model.source == 'table' ? model.table : null,
        );
        if (tables == null) return _error('asset', 'source');
        await ctx.checkpoint();
        if (model.source == 'search') {
          ranking = rankTables([
            for (final group in groups) prints[group.symbols.first],
          ], tables).take(_tables).toList();
          table = ranking.first.key;
        } else {
          table = model.table;
        }
        final symbols = tables[table];
        if (symbols == null) return _error('table', 'table');
        groups = _match(groups, prints, symbols, model.match);
      default:
        final error = await _guess(groups, boxes.length, model.source, ctx);
        if (error != null) return Err(error);
    }
    if (edits.bytes == null || edits.bytes == model.file.size) {
      groups = editGroups(groups, edits, boxes.length);
    }

    final group = List.filled(boxes.length, 0);
    for (final (i, SymbolGroup(:symbols)) in groups.indexed) {
      for (final symbol in symbols) {
        group[symbol] = i;
      }
    }
    final before = _spaces(lines);
    final text = [
      for (var i = 0; i < boxes.length; i++)
        '${before[i]}${groups[group[i]].text ?? _unknown}',
    ].join();
    await ctx.checkpoint();
    return Ok(
      SectionsOutput([
        (
          labelKey: 'symbol_replacer.text',
          output: CustomOutput(
            kind: 'symbol_replacer',
            copy: text,
            data: {
              'table': table,
              'width': brightness.width,
              'height': brightness.height,
              'symbols': [
                for (final (i, box) in boxes.indexed)
                  {
                    'box': [box.left, box.top, box.width, box.height],
                    'group': group[i],
                    'before': before[i],
                  },
              ],
              'groups': [
                for (final SymbolGroup(:text, :name, :similarity) in groups)
                  {
                    'text': text,
                    'name': name,
                    'similarity': similarity?.round(),
                  },
              ],
            },
          ),
        ),
        if (ranking.isNotEmpty)
          (
            labelKey: 'symbol_replacer.tables',
            output: TableOutput(
              const ['symbol_replacer.table', 'symbol_replacer.similarity'],
              [
                for (final (:key, :similarity) in ranking)
                  ['$symbolTablePrefix$key.title', '${similarity.round()} %'],
              ],
              translatedColumns: const {0},
              sortTranslated: false,
            ),
          ),
        (labelKey: 'symbol_replacer.picture', output: _framed(picture, boxes)),
      ]),
    );
  }

  Err<ToolOutput> _error(String name, String field) => Err(
    AppException('error_symbol_replacer_$name', fields: {'field': field}),
  );

  /// Jedes Zeichen bekommt sein ähnlichstes Symbol, gleiche Symbole sind eine
  /// Gruppe. Nur was zu keinem passt, bleibt in der bisherigen.
  List<SymbolGroup> _match(
    List<SymbolGroup> groups,
    List<SymbolPrint> prints,
    List<TableSymbol> table,
    int match,
  ) {
    final byName = <String, SymbolGroup>{};
    final rest = <SymbolGroup>[];
    for (final group in groups) {
      final open = <int>[];
      for (final symbol in group.symbols) {
        final best = bestSymbol(prints[symbol], table);
        if (best == null || best.similarity < match) {
          open.add(symbol);
          continue;
        }
        final found = byName[best.symbol.name] ??= SymbolGroup([])
          ..text = best.symbol.code
          ..name = best.symbol.name
          ..similarity = 0;
        found
          ..symbols.add(symbol)
          ..similarity = max(found.similarity!, best.similarity);
      }
      if (open.isNotEmpty) rest.add(SymbolGroup(open));
    }
    for (final group in byName.values) {
      group.symbols.sort();
    }
    return [...byName.values, ...rest]
      ..sort((a, b) => a.symbols.first.compareTo(b.symbols.first));
  }

  /// Jede Gruppe ist ein Buchstabe; welcher, sagt die Häufigkeit in [language].
  Future<AppException?> _guess(
    List<SymbolGroup> groups,
    int count,
    String language,
    RunContext ctx,
  ) async {
    final letters = quadgramLetters[language]!;
    if (groups.length > letters.length) {
      return AppException(
        'error_symbol_replacer_groups',
        fields: {
          'field': 'source',
          'count': groups.length,
          'max': letters.length,
        },
      );
    }
    if (count < 4) {
      return const AppException(
        'error_symbol_replacer_short',
        fields: {'field': 'source'},
      );
    }
    final text = List.filled(count, 0);
    for (final (i, group) in groups.indexed) {
      for (final symbol in group.symbols) {
        text[symbol] = i;
      }
    }
    switch (await loadQuadgrams(language, ctx)) {
      case Err(:final error):
        return error;
      case Ok(:final value):
        final key = await breakSubstitution(text, letters.length, value, ctx);
        for (final (i, group) in groups.indexed) {
          group.text = letters[key.indexOf(i)].toUpperCase();
        }
        return null;
    }
  }

  /// Was vor jedem Zeichen steht: eine neue Zeile, ein Leerzeichen, wenn eine
  /// ganze Zeichenbreite frei ist, sonst nichts. Stehen alle Zeichen so weit
  /// auseinander, zählt erst eine größere Lücke.
  List<String> _spaces(List<List<SymbolBox>> lines) {
    final widest = lines.expand((line) => line).map((b) => b.width).reduce(max);
    final gaps = [
      for (final line in lines)
        for (var i = 1; i < line.length; i++) line[i].left - line[i - 1].right,
    ]..sort();
    final usual = gaps.isEmpty ? 0 : gaps[(gaps.length - 1) ~/ 2];
    final word = max(widest, usual * 3 ~/ 2);
    return [
      for (final (row, line) in lines.indexed)
        for (final (i, box) in line.indexed)
          if (i == 0)
            row == 0 ? '' : '\n'
          else
            box.left - line[i - 1].right > word ? ' ' : '',
    ];
  }

  /// Das Bild mit einem Rahmen um jedes Zeichen.
  BinaryOutput _framed(Picture picture, List<SymbolBox> boxes) {
    final samples = imageSamples(picture, channels: 4);
    final (:width, :height, channels: _, :data) = samples;
    void dot(int x, int y) {
      if (x < 0 || y < 0 || x >= width || y >= height) return;
      data.setAll((y * width + x) * 4, const [0xFF, 0x98, 0x00, 0xFF]);
    }

    // Außen herum, damit das Zeichen selbst frei bleibt.
    final thick = max(1, max(width, height) ~/ 600);
    for (final box in boxes) {
      for (var i = 1; i <= thick; i++) {
        for (var x = box.left - i; x < box.right + i; x++) {
          dot(x, box.top - i);
          dot(x, box.bottom - 1 + i);
        }
        for (var y = box.top - i; y < box.bottom + i; y++) {
          dot(box.left - i, y);
          dot(box.right - 1 + i, y);
        }
      }
    }
    final file = samplesPng('symbols.png', samples);
    return BinaryOutput(file.bytes, mime: 'image/png', name: file.name);
  }
}

ToolEntry createEntry() => const ToolEntry(SymbolReplacerTool());
