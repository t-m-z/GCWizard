/// Spielbrett (`BoardFieldKind`): Kästchen antippen, Zeichen wählen und darunter
/// dasselbe als Text.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import '../ui_kit/gcw_painter.dart';

/// Größte Breite des Bretts, auch eines breiten (`BoardInput.wide`).
const _maxSide = 400.0, _maxWideSide = 800.0;

class GcwBoardField extends StatefulWidget {
  const GcwBoardField({
    super.key,
    required this.input,
    required this.controller,
    required this.locale,
    required this.label,
    required this.board,
  });

  /// Das Textfeld.
  final Widget input;
  final TextEditingController controller;
  final String locale;
  final String label;

  /// `null`, wenn das Tool kein Brett hat: dann bleibt das Textfeld.
  final BoardInput? board;

  @override
  State<GcwBoardField> createState() => _GcwBoardFieldState();
}

class _GcwBoardFieldState extends State<GcwBoardField> {
  /// Nur eine Marke, kein Wert des Formulars.
  String? _selected;

  void _set(String text) => widget.controller.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  @override
  Widget build(BuildContext context) {
    final board = widget.board;
    if (board == null) return widget.input;
    final text = widget.controller.text;
    final selected = board.cells.contains(_selected) ? _selected : null;
    VoidCallback? change(String Function(String cell) next) =>
        selected == null ? null : () => _set(next(selected));
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: board.wide ? _maxWideSide : _maxSide,
          ),
          child: GcwPainter(
            scene: board.scene(board.read(text), selected: selected),
            semanticLabel: widget.label,
            onTap: (cell) => switch (board.toggled) {
              final toggled? => _set(toggled(text, cell)),
              null => setState(() => _selected = cell),
            },
          ),
        ),
        if (board.keys.isNotEmpty) const SizedBox(height: GcwMetrics.space8),
        if (board.keys.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: GcwMetrics.space4,
            runSpacing: GcwMetrics.space4,
            children: [
              for (final key in board.keys)
                SizedBox(
                  width: GcwMetrics.minTap,
                  child: OutlinedButton(
                    key: ValueKey('board.$key'),
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: change((cell) => board.typed(text, cell, key)),
                    child: Text(key),
                  ),
                ),
              IconButton(
                key: const ValueKey('board.erase'),
                tooltip: tr(widget.locale, 'board.erase'),
                icon: const Icon(Icons.backspace_outlined),
                onPressed: change((cell) => board.erased(text, cell)),
              ),
            ],
          ),
        const SizedBox(height: GcwMetrics.space8),
        widget.input,
      ],
    );
  }
}
