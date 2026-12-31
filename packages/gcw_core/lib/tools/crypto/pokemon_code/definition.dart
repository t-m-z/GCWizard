/// Pokémon-Code: Silben statt Buchstaben: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const pokemonCodeDefinition = ToolDefinition(
  id: 'pokemon_code',
  aliases: [ToolAlias('Pokemon_pokemon_code')],
  titleKey: 'tool.pokemon_code',
  descriptionKey: 'pokemon_code.description',
  exampleKey: 'pokemon_code.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'pokemon_code.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['pokemon_code.keywords'],
);
