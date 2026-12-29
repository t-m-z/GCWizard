/// Ganze Zahlen beliebiger Größe aus Eingabefeldern (ARC-027).
///
/// Als Text, weil ein Zahlenfeld im Browser nur bis 2^53 genau ist.
library;

import '../../src/result.dart';

/// So viele Ziffern darf eine Zahl haben; mehr dauert zu lange.
const maxWholeNumberDigits = 500;

/// Eine ganze Zahl ab [min] im Feld [field]. Leerzeichen dürfen die Ziffern
/// gruppieren.
Result<BigInt> wholeNumber(String text, String field, {BigInt? min}) =>
    _parse(text.replaceAll(RegExp(r'\s'), ''), field).flatMap(
      (value) => min != null && value < min
          ? Err(
              AppException(
                'error_whole_number_min',
                fields: {'field': field, 'min': '$min'},
              ),
            )
          : Ok(value),
    );

/// Mehrere ganze Zahlen im Feld [field], getrennt durch Leerzeichen, Komma
/// oder Semikolon.
Result<List<BigInt>> wholeNumbers(String text, String field) {
  final numbers = <BigInt>[];
  for (final part in text.split(RegExp(r'[\s,;]+'))) {
    if (part.isEmpty) continue;
    switch (_parse(part, field)) {
      case Ok(:final value):
        numbers.add(value);
      case Err(:final error):
        return Err(error);
    }
  }
  return numbers.isEmpty ? _invalid(field) : Ok(numbers);
}

Result<BigInt> _parse(String text, String field) {
  final digits = text.replaceFirst('−', '-');
  if (!RegExp(r'^[+-]?[0-9]+$').hasMatch(digits)) return _invalid(field);
  if (digits.length > maxWholeNumberDigits) {
    return Err(
      AppException(
        'error_whole_number_length',
        fields: {'field': field, 'max': maxWholeNumberDigits},
      ),
    );
  }
  return Ok(BigInt.parse(digits));
}

Err<Never> _invalid(String field) =>
    Err(AppException('error_whole_number', fields: {'field': field}));
