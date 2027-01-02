/// Zahlenpyramide: Jeder Stein ist die Summe der beiden Steine darunter.
///
/// Ein Stein in der Höhe h über dem Grund ist die Summe der h + 1 Grundsteine
/// unter ihm, jeder so oft gezählt, wie das Pascalsche Dreieck angibt. Jeder
/// bekannte Stein ist damit eine lineare Gleichung in den Grundsteinen.
library;

/// Werte Reihe für Reihe von der Spitze; `null` ist unbekannt.
typedef Pyramid = List<List<int?>>;

/// Größter Grundstein, über dem kein bekannter Stein liegt.
const _largest = 1000;

/// Alle Grundreihen, die zu [known] passen, von links gelesen aufsteigend.
/// Gesucht sind ganze Zahlen ab 0. Jeder Schritt liefert eine Lösung oder `null`,
/// damit der Lauf zwischendurch anhalten kann.
Iterable<List<int>?> pyramidBases(Pyramid known) sync* {
  final size = known.length;
  final equations = _equations(known);
  final solved = _eliminate(equations, size);
  if (solved == null) return;

  final bounds = _Bounds(known, [...equations, ...solved.values]);
  // Offene Anfänge; der letzte ist der nächste. Je Stein liegt nur der kleinste
  // noch nicht geprüfte Wert da, sonst wären es zu viele. Die Grenzen gelten
  // für alle Steine, wenn [base] feststeht.
  final open = <(List<int> base, int value, _Ranges ranges)>[];
  void add(List<int> base, _Ranges ranges) {
    final i = base.length;
    if (i < size) {
      open.add((base, ranges.low[bounds.ground + i], ranges));
    } else {
      open.add((base, 0, ranges));
    }
  }

  final start = bounds.start;
  if (!bounds.narrow(start)) return;
  add(const [], start);
  while (open.isNotEmpty) {
    final (base, value, ranges) = open.removeLast();
    final i = base.length;
    if (i == size) {
      yield base;
      continue;
    }
    final stone = bounds.ground + i;
    final row = solved[i];
    final fixed = row == null ? value : _divide(row, i, base);
    if (row == null && value < ranges.high[stone]) {
      open.add((base, value + 1, ranges));
    }
    if (fixed != null &&
        fixed >= ranges.low[stone] &&
        fixed <= ranges.high[stone]) {
      final next = ranges.copy()
        ..low[stone] = fixed
        ..high[stone] = fixed;
      if (bounds.narrow(next)) add([...base, fixed], next);
    }
    yield null;
  }
}

/// Kleinster und größter möglicher Wert je Stein, Reihe für Reihe von der
/// Spitze.
final class _Ranges {
  _Ranges(this.low, this.high);

  final List<int> low, high;

  _Ranges copy() => _Ranges([...low], [...high]);
}

/// Engt die Werte aller Steine ein: über die Summe je drei Steine und über die
/// Gleichungen in den Grundsteinen.
final class _Bounds {
  _Bounds(this.known, List<List<BigInt>> equations) {
    final size = known.length;
    for (final equation in equations) {
      // Darüber rechnet das Web nicht mehr genau.
      final largest = equation.fold(BigInt.zero, (sum, v) => sum + v.abs());
      if (largest * BigInt.from(_most) > BigInt.from(0x1FFFFFFFFFFFFF))
        continue;
      _rows.add([for (final value in equation) value.toInt()]);
    }
    ground = size * (size - 1) ~/ 2;
  }

  /// Obergrenze eines Grundsteins.
  static const _most = 99999;

  /// Danach lohnt sich weiteres Einengen nicht.
  static const _rounds = 30;

  final Pyramid known;
  final List<List<int>> _rows = [];

  /// Nummer des ersten Grundsteins.
  late final int ground;

  _Ranges get start {
    final size = known.length;
    final low = <int>[], high = <int>[];
    for (final (row, stones) in known.indexed) {
      for (final (i, value) in stones.indexed) {
        low.add(value ?? 0);
        var most = value;
        // Ein Stein ist nie größer als ein bekannter über ihm.
        for (var y = 0; y < row; y++) {
          for (var x = i - (row - y); x <= i; x++) {
            if (x < 0 || x > y) continue;
            final above = known[y][x];
            if (above != null && (most == null || above < most)) most = above;
          }
        }
        high.add(most ?? (row == size - 1 ? _largest : -1));
      }
    }
    // Was kein bekannter Stein begrenzt, begrenzen die Steine darunter.
    for (var row = size - 2, at = ground - 1; row >= 0; row--) {
      for (var i = row; i >= 0; i--, at--) {
        if (high[at] < 0) high[at] = high[at + row + 1] + high[at + row + 2];
      }
    }
    return _Ranges(low, high);
  }

  /// Engt [ranges] ein; `false`, wenn für einen Stein nichts übrig bleibt.
  bool narrow(_Ranges ranges) {
    final _Ranges(:low, :high) = ranges;
    var changed = true;
    for (var round = 0; changed && round < _rounds; round++) {
      changed = false;
      for (var row = 0, top = 0; row < known.length - 1; row++) {
        for (var i = 0; i <= row; i++, top++) {
          final a = top + row + 1, b = a + 1;
          if (low[a] + low[b] > low[top]) {
            low[top] = low[a] + low[b];
            changed = true;
          }
          if (high[a] + high[b] < high[top]) {
            high[top] = high[a] + high[b];
            changed = true;
          }
          for (final (one, other) in [(a, b), (b, a)]) {
            if (low[top] - high[other] > low[one]) {
              low[one] = low[top] - high[other];
              changed = true;
            }
            if (high[top] - low[other] < high[one]) {
              high[one] = high[top] - low[other];
              changed = true;
            }
          }
          if (low[top] > high[top] || low[a] > high[a] || low[b] > high[b]) {
            return false;
          }
        }
      }
      for (final row in _rows) {
        switch (_narrowRow(row, low, high)) {
          case null:
            return false;
          case final more:
            changed |= more;
        }
      }
    }
    return true;
  }

  /// Engt die Grundsteine über eine Gleichung ein: Hat sich etwas geändert?
  /// `null` bei einem Widerspruch.
  bool? _narrowRow(List<int> row, List<int> low, List<int> high) {
    final size = row.length - 1;
    // Der Rest, wenn alle Grundsteine so klein oder so groß wie möglich
    // beitragen.
    var most = row.last, least = row.last;
    var rest = row.last, common = 0;
    for (var i = 0; i < size; i++) {
      final factor = row[i];
      if (factor == 0) continue;
      final a = low[ground + i], b = high[ground + i];
      if (a == b) {
        rest -= factor * a;
      } else {
        common = common.gcd(factor);
      }
      most -= factor * (factor > 0 ? a : b);
      least -= factor * (factor > 0 ? b : a);
    }
    if (most < 0 || least > 0) return null;
    if (common == 0 ? rest != 0 : rest % common != 0) return null;
    var changed = false;
    for (var i = 0; i < size; i++) {
      final factor = row[i], at = ground + i;
      final a = low[at], b = high[at];
      if (factor == 0 || a == b) continue;
      final step = factor.abs();
      // Die Summen bleiben richtig, auch wenn Grenzen in dieser Schleife enger
      // werden; die nächste Runde rechnet sie neu.
      final int lowest, highest;
      if (factor > 0) {
        lowest = b - (-least) ~/ step;
        highest = a + most ~/ step;
      } else {
        lowest = b - most ~/ step;
        highest = a + (-least) ~/ step;
      }
      if (lowest > a) {
        low[at] = lowest;
        changed = true;
      }
      if (highest < b) {
        high[at] = highest;
        changed = true;
      }
      if (low[at] > high[at]) return null;
    }
    return changed;
  }
}

/// Die ganze Pyramide über [base].
List<List<int>> pyramidOver(List<int> base) {
  final rows = [base];
  while (rows.last.length > 1) {
    final below = rows.last;
    rows.add([for (var i = 1; i < below.length; i++) below[i - 1] + below[i]]);
  }
  return rows.reversed.toList();
}

/// Je bekanntem Stein die Faktoren der Grundsteine, am Ende sein Wert.
List<List<BigInt>> _equations(Pyramid known) {
  final size = known.length;
  final equations = <List<BigInt>>[];
  var factors = [BigInt.one];
  for (var height = 0; height < size; height++) {
    for (final (i, value) in known[size - 1 - height].indexed) {
      if (value == null) continue;
      final equation = List.filled(size + 1, BigInt.zero)
        ..setRange(i, i + factors.length, factors)
        ..last = BigInt.from(value);
      equations.add(equation);
    }
    factors = [
      BigInt.one,
      for (var i = 1; i < factors.length; i++) factors[i - 1] + factors[i],
      BigInt.one,
    ];
  }
  return equations;
}

/// Löst jede Gleichung nach ihrem letzten Stein auf. Danach hängt ein solcher
/// Stein nur noch von freien Steinen links von ihm ab. `null` bei einem
/// Widerspruch.
Map<int, List<BigInt>>? _eliminate(List<List<BigInt>> equations, int size) {
  final rest = [
    for (final equation in equations) [...equation],
  ];
  final solved = <int, List<BigInt>>{};
  for (var column = size - 1; column >= 0; column--) {
    final at = rest.indexWhere((row) => row[column] != BigInt.zero);
    if (at < 0) continue;
    final pivot = rest.removeAt(at);
    for (final row in [...rest, ...solved.values]) {
      if (row[column] == BigInt.zero) continue;
      final a = pivot[column], b = row[column];
      for (var i = 0; i <= size; i++) {
        row[i] = row[i] * a - pivot[i] * b;
      }
      final common = row.fold(BigInt.zero, (g, value) => g.gcd(value));
      if (common > BigInt.one) {
        for (var i = 0; i <= size; i++) {
          row[i] ~/= common;
        }
      }
    }
    solved[column] = pivot;
  }
  return rest.any((row) => row.last != BigInt.zero) ? null : solved;
}

/// Wert des Steins [column] aus seiner Gleichung und den Steinen links davon;
/// `null`, wenn er keine ganze Zahl ist.
int? _divide(List<BigInt> row, int column, List<int> base) {
  var value = row.last;
  for (final (i, known) in base.indexed) {
    value -= row[i] * BigInt.from(known);
  }
  return value % row[column] == BigInt.zero
      ? (value ~/ row[column]).toInt()
      : null;
}
