/// Gemeinsames der esoterischen Programmiersprachen: Schritte und Ausgabe
/// zählen, Endlosschleifen beenden, das Ergebnis zeigen (ARC-027).
library;

import '../../src/output.dart';
import '../../src/result.dart';
import '../../src/run_contract.dart';

/// So viele Zeichen darf ein Programm höchstens ausgeben.
const programOutputLimit = 100000;

/// So viele Schritte zeigt die Tabelle „Schritte“ höchstens.
const programTraceLimit = 500;

/// Das Programm kann nicht weiterlaufen. [code] ist der Textschlüssel des
/// Grundes.
final class ProgramStopped implements Exception {
  const ProgramStopped(this.code);

  static const steps = ProgramStopped('error_program_steps');
  static const noInput = ProgramStopped('error_program_no_input');
  static const invalidInput = ProgramStopped('error_program_invalid_input');
  static const command = ProgramStopped('error_program_command');
  static const memory = ProgramStopped('error_program_memory');
  static const loopOpen = ProgramStopped('error_program_loop_open');
  static const loopClose = ProgramStopped('error_program_loop_close');
  static const stack = ProgramStopped('error_program_stack');
  static const position = ProgramStopped('error_program_position');
  static const division = ProgramStopped('error_program_division');
  static const noEnd = ProgramStopped('error_program_no_end');

  final String code;
}

/// Ein laufendes Programm.
///
/// In der Schleife: `if (run.step()) await run.pause();`.
final class ProgramRun {
  ProgramRun(this._ctx, this._stepLimit);

  final RunContext _ctx;
  final int _stepLimit;
  final _output = StringBuffer();
  int _steps = 0;

  int get steps => _steps;
  String get output => _output.toString();

  /// Zählt einen Schritt. Bei `true` ist eine [pause] fällig.
  bool step() {
    if (++_steps > _stepLimit) throw ProgramStopped.steps;
    return _steps % 4096 == 0;
  }

  Future<void> pause() => _ctx.checkpoint();

  void write(String text) {
    _output.write(text);
    if (_output.length > programOutputLimit) {
      throw const ProgramStopped('error_program_output');
    }
  }

  /// Zeichen mit diesem Wert ausgeben.
  void writeCode(int code) {
    if (code < 0 || code > 0x10FFFF) {
      throw const ProgramStopped('error_program_code');
    }
    write(String.fromCharCode(code));
  }
}

/// Führt [body] aus und zeigt die Ausgabe, danach die Abschnitte aus [more].
///
/// Bricht das Programm ab, stehen die Ausgabe bis dahin und der Grund im
/// Ergebnis. Ohne Ausgabe ist es ein Fehler.
Future<Result<ToolOutput>> runProgram(
  RunContext ctx,
  Future<void> Function(ProgramRun run) body, {
  int stepLimit = 5000000,
  List<({String labelKey, ToolOutput output})> Function()? more,
}) async {
  final run = ProgramRun(ctx, stepLimit);
  String? stopped;
  try {
    await body(run);
  } on ProgramStopped catch (stop) {
    stopped = stop.code;
  }
  final text = run.output.replaceAll('\u0000', '');
  final extra = more?.call() ?? const [];
  if (stopped == null && extra.isEmpty) return Ok(TextOutput(text));
  if (stopped != null && text.isEmpty && extra.isEmpty) {
    return Err(AppException(stopped, fields: const {'field': 'input'}));
  }
  return Ok(
    SectionsOutput([
      (labelKey: 'program.output', output: TextOutput(text)),
      if (stopped != null)
        (
          labelKey: 'program.stopped',
          output: TableOutput(
            const ['program.reason', 'program.steps'],
            [
              [stopped, '${run.steps}'],
            ],
            translatedColumns: const {0},
          ),
        ),
      ...extra,
    ]),
  );
}

/// Fehler eines Generators: Dieses Zeichen kann das Programm nicht ausgeben.
Err<ToolOutput> characterNotPossible(int codePoint) => Err(
  AppException(
    'error_program_character',
    fields: {'field': 'input', 'character': String.fromCharCode(codePoint)},
  ),
);

/// Erstes Zeichen in [text] mit einem Wert über [max], sonst `null`.
int? characterAbove(String text, int max) {
  for (final rune in text.runes) {
    if (rune > max) return rune;
  }
  return null;
}
