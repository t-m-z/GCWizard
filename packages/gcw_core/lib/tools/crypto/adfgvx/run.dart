/// ADFGX und ADFGVX: Quadrat mit Spaltentausch: das Tool.
library;

import '../../../domain/letter_square/letter_square.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AdfgvxTool extends CodecTool<AdfgvxModel> {
  const AdfgvxTool();

  @override
  ToolDefinition get definition => adfgvxDefinition;

  @override
  AdfgvxModel create(FieldValues values) => (
    input: values.text('input'),
    labels: values.choice('labels').toUpperCase(),
    key: values.text('key'),
    order: values.choice('order'),
    transposition: values.text('transposition').toUpperCase(),
  );

  @override
  Result<ToolOutput> encode(AdfgvxModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(AdfgvxModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(AdfgvxModel model, {required bool decrypt}) {
    final labels = model.labels;
    final square = LetterSquare(
      size: labels.length,
      key: model.key,
      order: model.order,
    );
    final String text;
    if (decrypt) {
      final cipher = [
        for (final char in model.input.toUpperCase().split(''))
          if (labels.contains(char)) labels.indexOf(char),
      ];
      final plain = List.filled(cipher.length, 0);
      for (final (i, target) in _order(cipher.length, model).indexed) {
        plain[target] = cipher[i];
      }
      text = [
        for (var i = 0; i + 1 < plain.length; i += 2)
          square.at(plain[i], plain[i + 1]),
      ].join();
    } else {
      final plain = [
        for (final (row, column) in square.positions(model.input))
          labels[row] + labels[column],
      ].join();
      text = insertEveryNthCharacter(
        [for (final i in _order(plain.length, model)) plain[i]].join(),
        5,
        ' ',
      );
    }
    return Ok(squareResult(text, square.grid(labels, labels)));
  }

  /// Zeilenweise unter den Schlüssel geschrieben, spaltenweise in der
  /// Reihenfolge seiner Buchstaben gelesen.
  static List<int> _order(int length, AdfgvxModel model) {
    final key = model.transposition;
    if (key.isEmpty) return [for (var i = 0; i < length; i++) i];
    final columns = List.generate(key.length, (i) => i)
      ..sort((a, b) {
        final order = key[a].compareTo(key[b]);
        return order != 0 ? order : a - b;
      });
    return [
      for (final column in columns)
        for (var i = column; i < length; i += key.length) i,
    ];
  }
}

ToolEntry createEntry() => const ToolEntry(AdfgvxTool());
