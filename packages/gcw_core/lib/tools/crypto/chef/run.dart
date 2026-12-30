/// Chef: das Tool.
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'generator.dart';
import '../../../domain/esoteric/chef_kitchen.dart';
import 'model.dart';
import '../../../domain/esoteric/chef_recipe.dart';

final class ChefTool extends CodecTool<ChefModel> {
  const ChefTool();

  @override
  ToolDefinition get definition => chefDefinition;

  @override
  ChefModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      input: values.text('input'),
      programInput: encode ? '' : values.text('program_input'),
      language: encode ? values.choice('language') : 'en',
      sideDishes: encode && values.flag('side_dishes'),
      title: encode ? values.text('title') : '',
      comment: encode ? values.text('comment') : '',
      time: encode ? values.integer('time') : 0,
      temperature: encode ? values.integer('temperature') : 0,
      seed: values.integer('seed'),
    );
  }

  @override
  Result<ToolOutput> encode(ChefModel model, RunContext ctx) => Ok(
    TextOutput(
      model.input.isEmpty ? '' : writeChef(model, SeededRandom(model.seed)),
    ),
  );

  @override
  Future<Result<ToolOutput>> decode(ChefModel model, RunContext ctx) async {
    if (model.input.trim().isEmpty) return const Ok(TextOutput(''));
    final ChefBook book;
    try {
      book = readChef(model.input);
    } on ChefSyntaxError catch (error) {
      return Err(
        AppException(
          error.code,
          fields: {'field': 'input', 'line': error.line},
        ),
      );
    }
    if (book.main.serves == null &&
        ![book.main, ...book.sideDishes.values].any(
          (recipe) =>
              recipe.steps.any((s) => s.action == ChefAction.refrigerate),
        )) {
      return const Err(
        AppException('error_chef_no_serves', fields: {'field': 'input'}),
      );
    }
    late ChefKitchen kitchen;
    var finished = false;
    return runProgram(
      ctx,
      (run) async {
        kitchen = ChefKitchen(
          run,
          book,
          model.programInput,
          SeededRandom(model.seed),
        );
        await kitchen.cook();
        finished = true;
      },
      stepLimit: 2000000,
      more: () => [
        if (!finished)
          (labelKey: 'chef.sentence', output: TextOutput(kitchen.sentence))
        else if (kitchen.asText case final text when text.trim().isNotEmpty)
          (labelKey: 'chef.as_text', output: TextOutput(text)),
      ],
    );
  }
}

ToolEntry createEntry() => const ToolEntry(ChefTool());
