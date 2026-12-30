/// Pokémon-Code: Silben statt Buchstaben: das Tool.
library;

import '../../../domain/substitution/pokemon.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PokemonCodeTool extends CodecTool<PokemonCodeModel> {
  const PokemonCodeTool();

  @override
  ToolDefinition get definition => pokemonCodeDefinition;

  @override
  PokemonCodeModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(PokemonCodeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(PokemonCodeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    PokemonCodeModel model, {
    required bool decrypt,
  }) {
    return Ok(
      TextOutput(
        decrypt ? decodePokemon(model.input) : encodePokemon(model.input),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(PokemonCodeTool());
