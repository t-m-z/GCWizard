/// Buchchiffre: Text als Stellen in einem Buch: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const bookCipherDefinition = ToolDefinition(
  id: 'book_cipher',
  aliases: [ToolAlias('BookCipher_book_cipher')],
  titleKey: 'tool.book_cipher',
  descriptionKey: 'book_cipher.description',
  exampleKey: 'book_cipher.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'book_cipher.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'book',
      'book_cipher.book',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
    FieldSpec(
      'units',
      'book_cipher.format',
      ChoiceFieldKind([
        Choice('section_row_word', 'book_cipher.format_section_row_word'),
        Choice('row_word', 'book_cipher.format_row_word'),
        Choice('word', 'book_cipher.format_word'),
        Choice(
          'section_row_word_char',
          'book_cipher.format_section_row_word_char',
        ),
        Choice('row_word_char', 'book_cipher.format_row_word_char'),
        Choice('word_char', 'book_cipher.format_word_char'),
        Choice('section_char', 'book_cipher.format_section_char'),
        Choice('row_char', 'book_cipher.format_row_char'),
        Choice('char', 'book_cipher.format_char'),
      ]),
      defaultValue: 'row_word_char',
    ),
    FieldSpec(
      'first_letter',
      'book_cipher.first_letter',
      FlagFieldKind(),
      defaultValue: false,
    ),
    FieldSpec('seed', 'seed.label', SeedFieldKind(), mode: 'encode'),
    FieldSpec(
      'counted',
      'book_cipher.counted',
      MultiFieldKind([
        Choice('letters', 'book_cipher.counted_letters'),
        Choice('digits', 'book_cipher.counted_digits'),
        Choice('accents', 'book_cipher.counted_accents'),
        Choice('spaces', 'book_cipher.counted_spaces'),
      ]),
      defaultValue: ['letters', 'digits', 'accents', 'spaces'],
    ),
    FieldSpec(
      'ignore',
      'book_cipher.ignore',
      TextFieldKind(),
      defaultValue: '.;+-:!?\'‘"&(){}[]/\\_',
    ),
  ]),
  keywords: ['book_cipher.keywords'],
);
