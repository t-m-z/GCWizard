/// Buchchiffre: Text als Stellen in einem Buch: das Tool.
library;

import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'book.dart';
import 'definition.dart';
import 'model.dart';

final class BookCipherTool extends CodecTool<BookCipherModel> {
  const BookCipherTool();

  @override
  ToolDefinition get definition => bookCipherDefinition;

  @override
  BookCipherModel create(FieldValues values) => (
    input: values.text('input'),
    book: values.text('book'),
    parts: values.choice('units').split('_'),
    firstLetter: values.flag('first_letter'),
    seed: values.mode == 'encode' ? values.integer('seed') : null,
    counted: values.choices('counted').toSet(),
    ignore: values.text('ignore'),
  );

  @override
  Result<ToolOutput> encode(BookCipherModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(BookCipherModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    BookCipherModel model, {
    required bool decrypt,
  }) {
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    final book = filterBook(model.book, model.counted, model.ignore);
    if (book.isEmpty) {
      return const Err(
        AppException('error_book_cipher_no_book', fields: {'field': 'book'}),
      );
    }
    final spots = bookSpots(book, model.parts);
    final words = !model.parts.contains('char');
    return Ok(
      TextOutput(
        decrypt ? _decode(model, spots, words) : _encode(model, spots, words),
      ),
    );
  }

  static String _decode(
    BookCipherModel model,
    Iterable<BookSpot> spots,
    bool words,
  ) {
    final numbers = [
      for (final match in RegExp('[0-9]+').allMatches(model.input))
        match[0]!.replaceFirst(RegExp('^0+(?=.)'), ''),
    ];
    final size = model.parts.length;
    final positions = [
      for (var i = 0; i + size <= numbers.length; i += size)
        numbers.sublist(i, i + size).join('.'),
    ];
    final wanted = positions.toSet();
    final found = {
      for (final spot in spots)
        if (wanted.contains(spot.position)) spot.position: spot.text,
    };
    return positions.map((position) {
      final text = toUpperCaseWithSZ(found[position] ?? '□');
      return words && model.firstLetter ? text[0] : text;
    }).join();
  }

  static String _encode(
    BookCipherModel model,
    Iterable<BookSpot> spots,
    bool words,
  ) {
    final byWord = model.parts.contains('word');
    final places = <String, List<String>>{};
    for (final (:position, :text) in spots) {
      if (byWord && model.firstLetter && !words && !position.endsWith('.1')) {
        continue;
      }
      final key = words && model.firstLetter ? text[0] : text;
      (places[toUpperCaseWithSZ(key)] ??= []).add(position);
    }
    // Ganze Wörter suchen: alle Stellen, je Wort eine Zeile.
    if (words && !model.firstLetter) {
      return [
        for (final word in model.input.trim().split(RegExp(r'\s+')))
          (places[toUpperCaseWithSZ(word)] ?? ['?']).join(' '),
      ].join('\n');
    }
    // Sonst je Buchstabe eine zufällige Stelle.
    final random = SeededRandom(model.seed!);
    final unknown = List.filled(model.parts.length, '?').join('.');
    return [
      for (final letter in toUpperCaseWithSZ(model.input).split(''))
        if (places[letter] case final list?)
          list[random.nextInt(list.length)]
        else
          unknown,
    ].join(' ');
  }
}

ToolEntry createEntry() => const ToolEntry(BookCipherTool());
