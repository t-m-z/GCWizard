/// `GcwKeyPad`: Tasten unter einem Textfeld (UI-406). Welche es sind, sagt das
/// Tool (`HasKeyPad`); Löschen gibt es immer.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import 'gcw_text_input.dart';

class GcwKeyPad extends StatelessWidget {
  const GcwKeyPad({
    super.key,
    required this.pad,
    required this.controller,
    required this.locale,
  });

  final KeyPad pad;
  final TextEditingController controller;
  final String locale;

  static const _keySize = Size.square(48);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, row) in pad.rows.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
          child: Wrap(
            spacing: GcwMetrics.space8,
            runSpacing: GcwMetrics.space8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final key in row)
                key == null
                    ? const SizedBox.square(dimension: 48)
                    : _key(context, key),
              if (i == pad.rows.length - 1)
                IconButton(
                  key: const ValueKey('keypad.delete'),
                  constraints: BoxConstraints.tight(_keySize),
                  tooltip: tr(locale, 'keypad.delete'),
                  icon: const Icon(Icons.backspace_outlined),
                  onPressed: () => deleteAtCursor(controller),
                ),
            ],
          ),
        ),
    ],
  );

  Widget _key(BuildContext context, PadKey key) {
    final name = key.nameKey == null ? null : tr(locale, key.nameKey!);
    final label = key.label ?? (key.text.trim().isEmpty ? name : key.text);
    final button = OutlinedButton(
      key: ValueKey('keypad.${key.text}'),
      style: OutlinedButton.styleFrom(
        minimumSize: _keySize,
        padding: const EdgeInsets.symmetric(horizontal: GcwMetrics.space8),
      ),
      onPressed: () => insertAtCursor(controller, key.text),
      child: identical(key, PadKey.space)
          ? Icon(Icons.space_bar, semanticLabel: name)
          : Text(
              label ?? key.text,
              semanticsLabel: name,
              // Einzelne Zeichen wie Punkt und Strich größer.
              style: label?.length == 1
                  ? TextStyle(
                      fontSize: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.fontSize,
                    )
                  : null,
            ),
    );
    return name == null || name == label
        ? button
        : Tooltip(message: name, excludeFromSemantics: true, child: button);
  }
}
