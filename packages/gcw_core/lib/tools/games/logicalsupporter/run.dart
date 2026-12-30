/// Logikrätsel-Helfer: das Tool.
library;

import 'dart:convert';

import '../../../src/board_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/logic_puzzle.dart';
import 'logic/puzzle_board.dart';
import 'logic/relation.dart';
import 'model.dart';

final class LogicalsupporterTool extends CalcTool<LogicalsupporterModel>
    implements HasBoardInput {
  const LogicalsupporterTool();

  @override
  ToolDefinition get definition => logicalsupporterDefinition;

  @override
  LogicalsupporterModel create(FieldValues values) => (
    categories: values.integer('categories'),
    items: values.integer('items'),
    names: values.text('names'),
    relations: values.text('relations'),
    file: values.optionalFile('file'),
  );

  @override
  BoardInput boardInput(Map<String, Object?> values) {
    int size(String id, int most, int fallback) => switch (values[id]) {
      final int size => size.clamp(2, most),
      _ => fallback,
    };
    return puzzleInput(
      size('categories', maxCategories, 4),
      size('items', maxItems, 5),
      '${values['names'] ?? ''}',
      '${values['relations'] ?? ''}',
    );
  }

  @override
  Result<ToolOutput> run(LogicalsupporterModel model, RunContext ctx) {
    final SavedPuzzle puzzle;
    if (model.file case final file?) {
      final saved = readSaved(utf8.decode(file.bytes, allowMalformed: true));
      if (saved == null) {
        return const Err(
          AppException('error_logic_file', fields: {'field': 'file'}),
        );
      }
      puzzle = (
        categories: saved.categories,
        items: saved.items,
        names: completeNames(saved.names, saved.categories, saved.items),
        relations: saved.relations,
      );
    } else {
      final (:relations, :unknown) = readRelations(model.relations);
      if (unknown.isNotEmpty) {
        return Err(
          AppException(
            'error_logic_relation',
            fields: {'field': 'relations', 'relation': unknown.first},
          ),
        );
      }
      puzzle = (
        categories: model.categories,
        items: model.items,
        names: readNames(model.names, model.categories, model.items),
        relations: relations,
      );
    }
    final solved = LogicPuzzle(
      puzzle.categories,
      puzzle.items,
      puzzle.relations,
    );
    if (solved.contradiction case final relation?) {
      return Err(
        AppException(
          'error_logic_contradiction',
          fields: {
            'field': model.file == null ? 'relations' : 'file',
            'relation': relationText(relation),
          },
        ),
      );
    }
    final lines = [
      for (final group in solved.groups)
        [
          for (final item in group)
            item == null ? '' : puzzle.names[item.category][item.item],
        ],
    ];
    return Ok(
      SectionsOutput([
        if (lines.isNotEmpty)
          (
            labelKey: 'logicalsupporter.solution',
            output: TextOutput(
              lines.map((line) => line.join('\t')).join('\n'),
              display: lines
                  .map(
                    (line) => line
                        .map((name) => name.isEmpty ? '?' : name)
                        .join(' · '),
                  )
                  .join('\n'),
            ),
          ),
        (
          labelKey: 'logicalsupporter.grid',
          output: SceneOutput(
            [puzzleScene(solved, puzzle.names)],
            name: definition.id,
            display: '',
            large: true,
          ),
        ),
        // Damit man an einer geladenen Datei weiterarbeiten kann.
        if (model.file != null) ...[
          (
            labelKey: 'logicalsupporter.names',
            output: TextOutput(
              puzzle.names.map((row) => row.join(', ')).join('\n'),
            ),
          ),
          (
            labelKey: 'logicalsupporter.relations',
            output: TextOutput(relationsText(puzzle.relations)),
          ),
        ],
        (
          labelKey: 'logicalsupporter.saved',
          output: BinaryOutput(
            utf8.encode(
              writeSaved((
                categories: puzzle.categories,
                items: puzzle.items,
                names: puzzle.names,
                relations: solved.given,
              )),
            ),
            mime: 'application/json',
            name: 'logicalsupporter.json',
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(LogicalsupporterTool());
