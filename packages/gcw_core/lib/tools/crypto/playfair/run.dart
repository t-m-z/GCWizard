/// Playfair-Chiffre: Buchstabenpaare im Quadrat: das Tool.
library;

import '../../../domain/letter_square/letter_square.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PlayfairTool extends CodecTool<PlayfairModel> {
  const PlayfairTool();

  @override
  ToolDefinition get definition => playfairDefinition;

  @override
  PlayfairModel create(FieldValues values) => (
    input: values.text('input'),
    key: values.text('key'),
    merge: values.choice('merge'),
  );

  @override
  Result<ToolOutput> encode(PlayfairModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PlayfairModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(PlayfairModel model, {required bool decrypt}) {
    final square = LetterSquare(
      size: 5,
      key: _onlyLetters(model.key),
      merge: model.merge,
    );
    var text = square.prepare(_onlyLetters(model.input));
    if (!decrypt) text = _separateDoubles(text);
    if (text.length.isOdd) text += _filler(text[text.length - 1]);
    // Gleiche Zeile: Nachbar rechts, gleiche Spalte: Nachbar darunter, sonst die
    // anderen Ecken des Rechtecks. Beim Entschlüsseln links und darüber.
    final step = decrypt ? -1 : 1;
    final positions = square.positions(text);
    final pairs = [
      for (var i = 0; i < positions.length; i += 2)
        switch ((positions[i], positions[i + 1])) {
          ((final r1, final c1), (final r2, final c2)) when r1 == r2 =>
            square.at(r1, (c1 + step) % 5) + square.at(r2, (c2 + step) % 5),
          ((final r1, final c1), (final r2, final c2)) when c1 == c2 =>
            square.at((r1 + step) % 5, c1) + square.at((r2 + step) % 5, c2),
          ((final r1, final c1), (final r2, final c2)) =>
            square.at(r1, c2) + square.at(r2, c1),
        },
    ];
    return Ok(
      squareResult(
        pairs.join(decrypt ? '' : ' '),
        square.grid('12345', '12345'),
      ),
    );
  }

  static String _onlyLetters(String text) =>
      text.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');

  /// Zwischen zwei gleiche Buchstaben eines Paares kommt ein Füllbuchstabe.
  static String _separateDoubles(String text) {
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if (i + 1 == text.length || buffer.length.isEven) continue;
      if (text[i] == text[i + 1]) buffer.write(_filler(text[i]));
    }
    return '$buffer';
  }

  static String _filler(String letter) => letter == 'X' ? 'Q' : 'X';
}

ToolEntry createEntry() => const ToolEntry(PlayfairTool());
