/// Wortarithmetik und Symbolmatrix: das Tool.
library;

import '../../../domain/formulas/formula_mask.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/equation.dart';
import 'logic/word_solver.dart';
import 'model.dart';

/// Mehr Lösungen werden nicht gesucht.
const _maxSolutions = 100;

/// Größte Zahl für ein Wort, wenn in den Gleichungen keine steht.
const _defaultLargest = 100;

final class VerbalArithmeticTool extends CalcTool<VerbalArithmeticModel> {
  const VerbalArithmeticTool();

  @override
  ToolDefinition get definition => verbalArithmeticDefinition;

  @override
  VerbalArithmeticModel create(FieldValues values) => (
    letters: values.choice('kind') == 'letters',
    equations: values.text('equations'),
    leadingZeros: values.flag('leading_zeros'),
    largest: values.integer('largest'),
    number: values.integer('number'),
    formula: values.text('formula'),
  );

  @override
  Future<Result<ToolOutput>> run(
    VerbalArithmeticModel model,
    RunContext ctx,
  ) async {
    Err<ToolOutput> error(
      String code, {
      String field = 'equations',
      Map<String, Object> more = const {},
    }) => Err(AppException(code, fields: {'field': field, ...more}));

    final system = WordEquations(
      equationLines(model.equations),
      letters: model.letters,
    );
    if (system.unreadable case final line?) {
      return error('error_verbal_arithmetic_equation', more: {'line': line});
    }
    if (system.symbols.isEmpty) return error('error_verbal_arithmetic_empty');
    final symbols = system.symbols;
    final List<int> values;
    var notZero = const <int>{};
    if (model.letters) {
      if (symbols.length > 10) {
        return error(
          'error_verbal_arithmetic_letters',
          more: {'count': symbols.length},
        );
      }
      values = _digits(system);
      if (!model.leadingZeros) {
        notZero = {
          for (final equation in system.equations) ..._leading(equation.term),
        };
      }
    } else {
      final largest = model.largest > 0
          ? model.largest
          : system.largest > 0
          ? system.largest
          : _defaultLargest;
      values = [for (var i = 0; i <= largest; i++) i];
    }

    final found = <List<int>>[];
    if (values.isNotEmpty) {
      for (final solution in solveWords(
        system,
        values: values,
        notZero: notZero,
      )) {
        if (solution != null) found.add(solution);
        if (found.length == _maxSolutions) break;
        await ctx.checkpoint();
      }
    }
    if (found.isEmpty) {
      return model.letters
          ? error('error_board_unsolvable')
          : error('error_verbal_arithmetic_words', more: {'max': values.last});
    }
    if (model.number > found.length) {
      return error(
        'error_board_number',
        field: 'number',
        more: {'count': found.length},
      );
    }

    final solution = {
      for (final (i, value) in found[model.number - 1].indexed)
        symbols[i]: value,
    };
    return Ok(
      SectionsOutput([
        if (found.length > 1)
          (
            labelKey: 'board.count',
            output: TextOutput(
              found.length == _maxSolutions
                  ? '≥ $_maxSolutions'
                  : '${found.length}',
            ),
          ),
        if (model.formula.trim().isNotEmpty)
          (
            labelKey: 'verbal_arithmetic.formula',
            output: TextOutput(
              FormulaMask(model.formula, symbols).fill(solution),
            ),
          ),
        (
          labelKey: 'board.solution',
          output: TextOutput(
            [
              for (final equation in system.equations)
                _filled(equation.text, solution, letters: model.letters),
            ].join('\n'),
          ),
        ),
        (
          labelKey: 'verbal_arithmetic.values',
          output: TableOutput(
            const ['verbal_arithmetic.symbol', 'verbal_arithmetic.value'],
            [
              for (final MapEntry(:key, :value) in solution.entries)
                [key, '$value'],
            ],
          ),
        ),
      ]),
    );
  }

  /// Steht in einer einzelnen Gleichung schon eine Ziffer, ist sie für die
  /// Buchstaben vergeben. In einer Symbolmatrix gilt das nicht.
  static List<int> _digits(WordEquations system) => [
    for (var digit = 0; digit <= 9; digit++)
      if (system.equations.length > 1 ||
          !system.equations.single.text.contains('$digit'))
        digit,
  ];

  static Iterable<int> _leading(Term term) => switch (term) {
    DigitsTerm(:final digits) => digits.take(1).where((digit) => digit >= 0),
    OperationTerm(:final left, :final right) => _leading(
      left,
    ).followedBy(_leading(right)),
    _ => const [],
  };

  static final _word = RegExp(r'[\p{L}\p{N}_]+', unicode: true);

  static String _filled(
    String text,
    Map<String, int> values, {
    required bool letters,
  }) => text.replaceAllMapped(
    _word,
    (match) => letters
        ? [
            for (final rune in match[0]!.runes)
              if (String.fromCharCode(rune) case final char)
                '${values[char] ?? char}',
          ].join()
        : '${values[match[0]] ?? match[0]}',
  );
}

ToolEntry createEntry() => const ToolEntry(VerbalArithmeticTool());
