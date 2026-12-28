/// Vertrag der Zahlenfolgen (TOOL-013, EXT-014, EXT-025, T4).
///
/// Ein Mitglied beschreibt nur, **woher** seine Werte kommen ([SequenceSource])
/// und wie weit es reicht ([NumberSequence]). Die Abfragen (n-te Zahl, Bereich,
/// Zahl finden, Zahlenlänge, Ziffernfolge) stehen einmal hier und gelten für
/// jede Folge.
///
/// Positionen zählen ab 1, wie in der alten App.
library;

import 'assets.dart';
import 'result.dart';
import 'run_contract.dart';

/// Wert an Index `n` (0-basiert).
typedef SequenceFunction = BigInt Function(int n);

/// Woher die Werte einer Folge kommen: Formel, Iteration, Liste oder Datei.
sealed class SequenceSource {
  const SequenceSource();
}

/// Jeder Wert lässt sich direkt berechnen.
final class FormulaSource extends SequenceSource {
  final SequenceFunction valueAt;
  const FormulaSource(this.valueAt);
}

/// Die Werte entstehen der Reihe nach.
final class IterativeSource extends SequenceSource {
  final Iterable<BigInt> Function() values;
  const IterativeSource(this.values);
}

/// Kurze Liste im Code.
final class ListSource extends SequenceSource {
  final List<String> values;
  const ListSource(this.values);
}

/// Lange Liste als Datei, ein Wert je Zeile (EXT-026, TOOL-021).
final class FileSource extends SequenceSource {
  final String path;
  const FileSource(this.path);
}

/// Eine Zahlenfolge mit ihren Grenzen.
final class NumberSequence {
  final SequenceSource source;

  /// Letzte Position, die die App anbietet.
  final int maxPosition;

  /// Größte Zahlenlänge, nach der gesucht werden kann.
  final int maxDigits;

  /// Letzte Position für die Suche nach einer Ziffernfolge; `null` =
  /// [maxPosition]. Kleiner bei Folgen, deren Zahlen sehr lang werden.
  final int? maxSearchPosition;

  /// Die Zahlen werden nie wieder kürzer. Dann endet eine Suche, sobald die
  /// Zahlen länger sind als gesucht.
  final bool growing;

  const NumberSequence(
    this.source, {
    required this.maxPosition,
    required this.maxDigits,
    this.maxSearchPosition,
    this.growing = true,
  });
}

/// Ein Wert mit seiner Position.
typedef SequenceItem = ({int position, BigInt value});

/// Erster Fund einer Ziffernfolge; [digit] ist ihre erste Stelle, ab 1.
typedef DigitsHit = ({int position, String number, int digit});

const _assetError = AppException('error_sequence_asset', kind: ErrorKind.io);

/// Die Zahlen von Position [from] bis [to].
Future<Result<List<SequenceItem>>> sequenceRange(
  NumberSequence sequence,
  int from,
  int to,
  RunContext ctx, {
  String fromField = 'from',
  String toField = 'to',
}) async {
  for (final (field, position) in [(fromField, from), (toField, to)]) {
    if (position > sequence.maxPosition) {
      return Err(
        AppException(
          'error_sequence_position',
          fields: {'field': field, 'max': sequence.maxPosition},
        ),
      );
    }
  }
  if (to < from) {
    return Err(
      AppException('error_sequence_order', fields: {'field': toField}),
    );
  }
  final items = <SequenceItem>[];
  final done = await _visit(sequence, ctx, from: from, to: to, (item) {
    items.add(item);
    return true;
  });
  return done ? Ok(items) : const Err(_assetError);
}

/// Position der Zahl [value].
Future<Result<int>> findInSequence(
  NumberSequence sequence,
  BigInt value,
  RunContext ctx, {
  String field = 'number',
}) async {
  int? found;
  final done = await _visit(sequence, ctx, to: sequence.maxPosition, (item) {
    if (item.value == value) found = item.position;
    // Ein Bit Abstand: Manche Folgen beginnen mit 2, 1.
    final past = sequence.growing && item.value.bitLength > value.bitLength + 1;
    return found == null && !past;
  });
  if (!done) return const Err(_assetError);
  return switch (found) {
    final position? => Ok(position),
    null => Err(
      AppException(
        'error_value_not_in_sequence',
        fields: {'field': field, 'max': sequence.maxPosition},
      ),
    ),
  };
}

/// Alle Zahlen mit [digits] Ziffern.
Future<Result<List<SequenceItem>>> sequenceNumbersWithLength(
  NumberSequence sequence,
  int digits,
  RunContext ctx, {
  String field = 'digits',
}) async {
  if (digits > sequence.maxDigits) {
    return Err(
      AppException(
        'error_sequence_digits_max',
        fields: {'field': field, 'max': sequence.maxDigits},
      ),
    );
  }
  final items = <SequenceItem>[];
  final done = await _visit(sequence, ctx, to: sequence.maxPosition, (item) {
    final length = item.value.toString().length;
    if (length == digits) items.add(item);
    return !sequence.growing || length <= digits;
  });
  if (!done) return const Err(_assetError);
  if (items.isEmpty) {
    return Err(
      AppException('error_sequence_no_number', fields: {'field': field}),
    );
  }
  return Ok(items);
}

/// Erste Zahl, in der die Ziffern [digits] vorkommen.
Future<Result<DigitsHit>> findDigitsInSequence(
  NumberSequence sequence,
  String digits,
  RunContext ctx, {
  String field = 'digits',
}) async {
  final last = sequence.maxSearchPosition ?? sequence.maxPosition;
  DigitsHit? hit;
  final done = await _visit(sequence, ctx, to: last, (item) {
    final number = item.value.toString();
    final index = number.indexOf(digits);
    if (index < 0) return true;
    hit = (position: item.position, number: number, digit: index + 1);
    return false;
  });
  if (!done) return const Err(_assetError);
  return switch (hit) {
    final hit? => Ok(hit),
    null => Err(
      AppException(
        'error_sequence_digits_not_found',
        fields: {'field': field, 'max': last},
      ),
    ),
  };
}

/// Prüft eine Eingabe aus Ziffern; `null` = in Ordnung.
AppException? digitsProblem(String text, String field) {
  if (text.isEmpty) {
    return AppException('error_field_missing', fields: {'field': field});
  }
  return RegExp(r'^[0-9]+$').hasMatch(text)
      ? null
      : AppException('error_sequence_not_digits', fields: {'field': field});
}

/// So oft (in Werten) wird auf Abbruch geprüft und Fortschritt gemeldet.
const _checkpointEvery = 16;
const _progressEvery = 1024;

/// Ruft [visit] für die Positionen [from] bis [to] auf, bis es `false` liefert.
/// Ergebnis `false`: Die Datei der Folge fehlt.
Future<bool> _visit(
  NumberSequence sequence,
  RunContext ctx,
  bool Function(SequenceItem item) visit, {
  int from = 1,
  required int to,
}) async {
  final Iterable<BigInt> values;
  var position = 1;
  switch (sequence.source) {
    case FormulaSource(:final valueAt):
      position = from;
      values = Iterable.generate(to - from + 1, (i) => valueAt(from - 1 + i));
    case IterativeSource(values: final iterate):
      values = iterate();
    case ListSource(values: final list):
      position = from;
      values = list.skip(from - 1).map(BigInt.parse);
    case FileSource(:final path):
      final lines = await _lines(ctx.assets, path);
      if (lines == null) return false;
      position = from;
      values = lines.skip(from - 1).map(BigInt.parse);
  }
  for (final value in values) {
    if (position > to) break;
    if (position % _checkpointEvery == 0) await ctx.checkpoint();
    if (position % _progressEvery == 0) ctx.progress(position, to);
    if (position >= from && !visit((position: position, value: value))) break;
    position++;
  }
  return true;
}

Future<List<String>?> _lines(AssetSource? assets, String path) async {
  if (assets == null) return null;
  try {
    return (await assets.loadString(path)).trim().split(RegExp(r'\s+'));
  } on Object {
    // Bewusst breit wie bei `flag_lookup`: Die App meldet eine fehlende Datei
    // als `FlutterError`, das Dateisystem als `FileSystemException`.
    return null;
  }
}
