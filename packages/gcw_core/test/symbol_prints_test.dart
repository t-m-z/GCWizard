// Passen die gespeicherten Fingerabdrücke noch zu den Symboltabellen?
import 'dart:convert';

import 'package:gcw_core/domain/symbol_recognition/table_prints.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import '../tool/symbol_prints.dart';
import 'support/run_tool.dart';

void main() {
  test(
    'Nach Änderungen an Symboltabellen: dart run tool/symbol_prints.dart',
    () async {
      final stored = jsonDecode(
        await libAssets.loadString(tablePrintsPath),
      ) as Map<String, Object?>;
      expect(
        {
          for (final MapEntry(:key, :value) in stored.entries)
            key: (value! as List<Object?>).first,
        },
        {
          for (final definition in symbolTableDefinitions)
            definition.id.substring(symbolTablePrefix.length): tableChecksum(
              definition.body as SymbolTableBody,
            ),
        },
      );
    },
  );
}
