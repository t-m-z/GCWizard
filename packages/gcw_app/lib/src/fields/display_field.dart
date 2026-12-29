/// Zeichen aus Segmenten (`DisplayFieldKind`): eine Zeichnung zum Antippen und
/// darunter dasselbe als Text.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import '../ui_kit/gcw_painter.dart';

/// Größte Breite und Höhe der Zeichnung.
const _side = 240.0;

class GcwDisplayField extends StatelessWidget {
  const GcwDisplayField({
    super.key,
    required this.input,
    required this.controller,
    required this.locale,
    required this.label,
    required this.display,
  });

  /// Das Textfeld.
  final Widget input;
  final TextEditingController controller;
  final String locale;
  final String label;

  /// `null`, wenn das Tool keine Zeichnung hat: dann bleibt das Textfeld.
  final DisplayInput? display;

  void _set(String text) => controller.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  @override
  Widget build(BuildContext context) {
    final display = this.display;
    if (display == null) return input;
    final text = controller.text;
    final scene = display.scene(display.current(text));
    final scale =
        _side / (scene.width > scene.height ? scene.width : scene.height);
    IconButton button(String id, IconData icon, String Function()? change) =>
        IconButton(
          key: ValueKey('display.$id'),
          tooltip: tr(locale, 'display.$id'),
          icon: Icon(icon),
          onPressed: change == null ? null : () => _set(change()),
        );
    return Column(
      children: [
        SizedBox(
          width: scene.width * scale,
          child: GcwPainter(
            scene: scene,
            semanticLabel: label,
            onTap: (segment) => _set(display.tapped(controller.text, segment)),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            button(
              'next',
              Icons.space_bar,
              () => DisplayInput.next(controller.text),
            ),
            button(
              'remove',
              Icons.backspace_outlined,
              text.isEmpty
                  ? null
                  : () => DisplayInput.removeLast(controller.text),
            ),
            button('clear', Icons.clear, text.isEmpty ? null : () => ''),
          ],
        ),
        const SizedBox(height: GcwMetrics.space8),
        input,
      ],
    );
  }
}
