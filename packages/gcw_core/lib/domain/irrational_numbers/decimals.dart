/// Nachkommastellen irrationaler Zahlen: lesen und durchsuchen (ARC-027).
library;

import 'dart:typed_data';

import '../../src/result.dart';
import '../../src/run_contract.dart';

/// So viele Nachkommastellen bietet jede Zahl.
const irrationalDecimals = 1111111;

/// Eine Zahl, deren Nachkommastellen in [path] stehen oder daraus folgen: Datei
/// mal [times] durch [dividedBy].
final class IrrationalNumber {
  /// Datei mit allen Ziffern ohne Komma: eine vor dem Komma, dahinter einige
  /// Stellen mehr als [irrationalDecimals], damit auch die
  /// letzte Stelle einer abgeleiteten Zahl stimmt.
  final String path;
  final int times;
  final int dividedBy;
  const IrrationalNumber(this.path, {this.times = 1, this.dividedBy = 1});
}

/// Ein Fund; [start] und [end] sind Nachkommastellen, ab 1.
typedef DecimalsHit = ({int start, int end, String value});

/// Die Nachkommastellen von [number].
Future<Result<String>> loadDecimals(
  IrrationalNumber number,
  RunContext ctx,
) async {
  const error = Err<String>(
    AppException('error_irrational_asset', kind: ErrorKind.io),
  );
  final assets = ctx.assets;
  if (assets == null) return error;
  final String text;
  try {
    text = (await assets.loadString(number.path)).trim();
  } on Object {
    // Bewusst breit wie bei den Zahlenfolgen: App und Dateisystem melden eine
    // fehlende Datei mit verschiedenen Klassen.
    return error;
  }
  return Ok(
    (number.times == 1 && number.dividedBy == 1
            ? text
            : _scale(text, number.times, number.dividedBy))
        .substring(1, irrationalDecimals + 1),
  );
}

const _zero = 0x30;

/// Die Zahl mit den Ziffern [digits] mal [times] durch [dividedBy], mit gleich
/// vielen Ziffern.
String _scale(String digits, int times, int dividedBy) {
  final out = Uint8List(digits.length);
  var carry = 0;
  for (var i = digits.length - 1; i >= 0; i--) {
    carry += (digits.codeUnitAt(i) - _zero) * times;
    out[i] = carry % 10;
    carry ~/= 10;
  }
  var rest = carry;
  for (var i = 0; i < out.length; i++) {
    rest = rest * 10 + out[i];
    out[i] = rest ~/ dividedBy % 10 + _zero;
    rest %= dividedBy;
  }
  return String.fromCharCodes(out);
}

/// Die [length] Stellen ab [start]; negativ: die Stellen bis [start].
Result<String> decimalRange(String decimals, int start, int length) {
  if (start > decimals.length || start + length - 1 > decimals.length) {
    return Err(
      AppException(
        'error_irrational_position',
        fields: {
          'field': start > decimals.length ? 'start' : 'length',
          'max': decimals.length,
        },
      ),
    );
  }
  if (length >= 0) return Ok(decimals.substring(start - 1, start - 1 + length));
  if (start + length < 0) {
    return const Err(
      AppException(
        'error_irrational_before_start',
        fields: {'field': 'length'},
      ),
    );
  }
  return Ok(decimals.substring(start + length, start));
}

/// Suchmuster aus [input]: ein regulärer Ausdruck für Ziffern, zum Beispiel
/// `3.14` oder `32{2}14`. Buchstaben, `*` und `+` fallen weg, weil sie riesige
/// Ergebnisse liefern würden.
Result<RegExp> decimalsPattern(String input, String field) {
  if (!input.contains(RegExp('[0-9]'))) {
    return Err(
      AppException('error_irrational_no_digit', fields: {'field': field}),
    );
  }
  final invalid = Err<RegExp>(
    AppException('error_irrational_pattern', fields: {'field': field}),
  );
  try {
    final pattern = RegExp(input.replaceAll(RegExp(r'[A-Za-z*+\s]'), ''));
    return pattern.hasMatch('') ? invalid : Ok(pattern);
  } on FormatException {
    return invalid;
  }
}

/// So oft (in Funden) wird auf Abbruch geprüft.
const _checkpointEvery = 1024;

/// Zählt alle Funde von [pattern] und liefert [limit] davon ab Nummer [first].
/// Funde überlappen sich nicht.
Future<({int count, List<DecimalsHit> hits})> searchDecimals(
  String decimals,
  RegExp pattern,
  RunContext ctx, {
  required int first,
  required int limit,
}) async {
  final hits = <DecimalsHit>[];
  var count = 0;
  for (final match in pattern.allMatches(decimals)) {
    if (match.start == match.end) continue;
    count++;
    if (count % _checkpointEvery == 0) await ctx.checkpoint();
    if (count >= first && hits.length < limit) {
      hits.add((start: match.start + 1, end: match.end, value: match[0]!));
    }
  }
  return (count: count, hits: hits);
}
