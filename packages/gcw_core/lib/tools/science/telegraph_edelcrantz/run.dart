/// Klappentelegraf von Niclas Edelcrantz (Schweden, 1795): das Tool.
library;

import '../../../domain/optical_telegraphs/edelcrantz.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/telegraph.dart';
import 'definition.dart';
import 'model.dart';

final Telegraph _telegraph = (
  id: 'telegraph_edelcrantz',
  input: edelcrantzInput,
  scene: edelcrantzScene,
);

final _books = {
  'year_1795': edelcrantzBook1795,
  'year_1808': edelcrantzBook1808,
  'museum': edelcrantzBookMuseum,
};

final class EdelcrantzTelegraphTool extends CodecTool<EdelcrantzModel>
    implements HasDisplayInput {
  const EdelcrantzTelegraphTool();

  @override
  ToolDefinition get definition => edelcrantzTelegraphDefinition;

  @override
  EdelcrantzModel create(FieldValues values) => (
    input: telegraphInput(values),
    book: _books[values.choice('code')]!,
    night: values.flag('night'),
  );

  @override
  DisplayInput displayInput(Map<String, Object?> values) => edelcrantzInput;

  @override
  Result<ToolOutput> encode(EdelcrantzModel model, RunContext ctx) => Ok(
    telegraphCodes(_telegraph, [
      for (final code in model.book.encode(model.input))
        model.night ? edelcrantzNight(code) : code,
    ]),
  );

  @override
  Result<ToolOutput> decode(EdelcrantzModel model, RunContext ctx) =>
      telegraphMeanings(
        _telegraph,
        model.input,
        (code) =>
            model.book.textsOf(model.night ? edelcrantzNight(code) : code),
      );
}

ToolEntry createEntry() => const ToolEntry(EdelcrantzTelegraphTool());
