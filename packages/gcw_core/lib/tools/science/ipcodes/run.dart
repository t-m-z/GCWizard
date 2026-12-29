/// IP-Schutzarten nach IEC 60529 und ISO 20653: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _codes = {
  'solids': ['0', '1', '2', '3', '4', '5/5K', '6/6K', 'X'],
  'water': [
    '0',
    '1',
    '2',
    '3',
    '4',
    '4K',
    '5',
    '6',
    '6K',
    '7',
    '8',
    '9',
    '9K',
    'X',
  ],
  'access': ['A', 'B', 'C', 'D'],
  'supplement': ['F', 'H', 'M', 'S', 'W'],
};

final class IpcodesTool extends CalcTool<IpcodesModel> {
  const IpcodesTool();

  @override
  ToolDefinition get definition => ipcodesDefinition;

  @override
  IpcodesModel create(FieldValues values) =>
      (position: values.choice('position'));

  @override
  Result<ToolOutput> run(IpcodesModel model, RunContext ctx) {
    final examples = model.position == 'solids';
    return Ok(
      TableOutput(
        [
          'ipcodes.code',
          'ipcodes.position_${model.position}',
          if (examples) 'ipcodes.example',
        ],
        [
          for (final code in _codes[model.position]!)
            [
              code,
              _key(model.position, code),
              if (examples)
                code == '0' || code == 'X'
                    ? ''
                    : '${_key(model.position, code)}_example',
            ],
        ],
        translatedColumns: {1, if (examples) 2},
        sortTranslated: false,
      ),
    );
  }

  /// `5/5K` hat den Textschlüssel `5`.
  static String _key(String position, String code) =>
      'ipcodes.${position}_${code.split('/').first.toLowerCase()}';
}

ToolEntry createEntry() => const ToolEntry(IpcodesTool());
