/// Rektaszension und Grad: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _number = r'(\d+(?:[.,]\d+)?)';

/// `4:27:40.386`, `4h 27min 40.386s` oder `4 27 40.386`.
final _hoursPattern = RegExp(
  '^([+-]?) ?$_number ?(?:[h: ] ?|\$)'
  '(?:$_number ?(?:(?:min|m|\'|[: ]) ?|\$)(?:$_number ?(?:s|"|\'\')?)?)?\$',
);

/// `66.918275°`, `66° 55.0965'` oder `66° 55' 5.79"`.
final _degreesPattern = RegExp(
  '^([+-]?) ?$_number ?(?:[°: ] ?|\$)'
  '(?:$_number ?(?:[\': ] ?|\$)(?:$_number ?(?:"|\'\')?)?)?\$',
);

/// Bis zu drei Zahlen mit je 60 Teilen als eine Zahl. Nur die letzte darf
/// Nachkommastellen haben.
double? parseSexagesimal(String text, RegExp pattern) {
  final match = pattern.firstMatch(
    text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll('−', '-')
        .replaceAll('′', "'")
        .replaceAll('″', '"'),
  );
  if (match == null) return null;
  final parts = [
    for (final part in [match[2], match[3], match[4]])
      if (part != null) part.replaceFirst(',', '.'),
  ];
  if (parts.take(parts.length - 1).any((part) => part.contains('.'))) {
    return null;
  }
  var value = 0.0;
  for (final (i, part) in parts.indexed) {
    value += double.parse(part) / const [1, 60, 3600][i];
  }
  // Größere Zahlen verlieren die Sekunden.
  if (value > 1000000) return null;
  return match[1] == '-' ? -value : value;
}

final class RightAscensionToDegreeTool
    extends CalcTool<RightAscensionToDegreeModel> {
  const RightAscensionToDegreeTool();

  @override
  ToolDefinition get definition => rightAscensionToDegreeDefinition;

  @override
  RightAscensionToDegreeModel create(FieldValues values) => (
    toDegrees: values.choice('direction') == 'degrees',
    value: values.text('value'),
  );

  @override
  Result<ToolOutput> run(RightAscensionToDegreeModel model, RunContext ctx) {
    if (model.toDegrees) {
      final hours = parseSexagesimal(model.value, _hoursPattern);
      if (hours == null) return _error('error_right_ascension_format');
      return Ok(_degrees(hours * 15));
    }
    final degrees = parseSexagesimal(model.value, _degreesPattern);
    if (degrees == null) return _error('error_right_ascension_degrees');
    // Auf Millisekunden genau.
    final (sign, h, m, s) = _split(degrees / 15, 1000);
    return Ok(
      TextOutput(
        '$sign${_two(h)}:${_two(m)}:${s.toStringAsFixed(3).padLeft(6, '0')}',
      ),
    );
  }

  static Result<ToolOutput> _error(String code) =>
      Err(AppException(code, fields: const {'field': 'value'}));

  static TableOutput _degrees(double value) {
    final minutes = (value.abs() * 60 * 1000000).round() / 1000000;
    final (sign, d, m, s) = _split(value, 1000000);
    return TableOutput(
      const [
        'right_ascension_to_degree.format',
        'right_ascension_to_degree.degrees',
      ],
      [
        ['DEC', '${decimalText(value, 10)}°'],
        [
          'DMM',
          "$sign${minutes ~/ 60}° ${decimalText(minutes.remainder(60), 6)}'",
        ],
        ['DMS', "$sign$d° $m' ${decimalText(s, 6)}\""],
      ],
    );
  }

  /// Vorzeichen, Ganze, Minuten und Sekunden; [precision] Teile je Sekunde.
  static (String, int, int, double) _split(double value, int precision) {
    final parts = (value.abs() * 3600 * precision).round();
    final seconds = parts ~/ precision;
    return (
      value < 0 && parts > 0 ? '-' : '',
      seconds ~/ 3600,
      seconds ~/ 60 % 60,
      parts % (60 * precision) / precision,
    );
  }

  static String _two(int value) => '$value'.padLeft(2, '0');
}

ToolEntry createEntry() => const ToolEntry(RightAscensionToDegreeTool());
