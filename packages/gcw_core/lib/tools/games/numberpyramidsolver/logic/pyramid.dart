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

  final limits = [
    for (var i = 0; i < size; i++)
      [
            for (final equation in equations)
              if (equation[i] > BigInt.zero)
                (equation.last ~/ equation[i]).toInt(),
          ].fold<int?>(null, (a, b) => a == null || b < a ? b : a) ??
          _largest,
  ];
  // Kann der Anfang [base] noch alle Gleichungen erfüllen?
  bool possible(List<int> base) => equations.every((equation) {
    var least = BigInt.zero, most = BigInt.zero;
    for (var i = 0; i < size; i++) {
      if (equation[i] == BigInt.zero) continue;
      final value = i < base.length ? base[i] : null;
      least += equation[i] * BigInt.from(value ?? 0);
      most += equation[i] * BigInt.from(value ?? limits[i]);
    }
    return least <= equation.last && equation.last <= most;
  });

  // Offene Anfänge; der letzte ist der nächste. Je freiem Stein liegt nur der
  // kleinste noch nicht geprüfte Wert da, sonst wären es zu viele.
  final open = <(List<int> base, int value)>[(const [], 0)];
  while (open.isNotEmpty) {
    final (base, value) = open.removeLast();
    final i = base.length;
    if (i == size) {
      yield base;
      continue;
    }
    final row = solved[i];
    if (row == null) {
      if (value < limits[i]) open.add((base, value + 1));
      final next = [...base, value];
      if (possible(next)) open.add((next, 0));
    } else {
      final fixed = _divide(row, i, base);
      if (fixed != null && fixed >= 0) {
        final next = [...base, fixed];
        if (possible(next)) open.add((next, 0));
      }
    }
    yield null;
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
