/// `GcwTextInput`: Textfeld des UI-Kits (UI-Handbuch 41, UI-Spec 04 §3.1, UI-027).
///
/// Was der Baustein über ein nacktes `TextField` hinaus festlegt:
/// - **Eingabeart** (`GcwInputType`): setzt Tastatur und Zeichenfilter gemeinsam.
/// - **Einfügen/Löschen** als Knöpfe im Feld; Löschen nur, solange Text da ist.
/// - **Eigenes Kontextmenü** (Langdruck, Rechtsklick): die Einträge der
///   Plattform plus „Zwischenablage…“, das die App-Zwischenablage öffnet.
/// - Autokorrektur und Wortvorschläge sind aus: Rätseltexte sind keine Wörter.
///
/// Der Wert lebt im `TextEditingController` aus `ToolForm` (eine Wahrheit,
/// DELTA-025); der Baustein hat kein eigenes `onChanged`.
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/locations.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../tokens.dart';

/// Eingabearten (Auszug aus dem UI-Kit). Jede Art bestimmt Tastatur und Filter.
enum GcwInputType {
  text(TextInputType.multiline, null),
  integer(TextInputType.numberWithOptions(signed: true), r'[0-9\-]'),
  decimal(
    TextInputType.numberWithOptions(decimal: true, signed: true),
    r'[0-9.,\-eE]',
  ),
  binarySpace(TextInputType.number, r'[01 ]'),
  hexSpace(TextInputType.text, r'[0-9A-Fa-f ]');

  const GcwInputType(this.keyboard, this.allowed);
  final TextInputType keyboard;

  /// Erlaubte Zeichen als Regex-Klasse für ein Zeichen; `null` = alles.
  final String? allowed;

  /// Entfernt Zeichen, die diese Eingabeart nicht erlaubt.
  String filter(String text) {
    final pattern = allowed;
    if (pattern == null) return text;
    final ok = RegExp(pattern);
    return text.split('').where(ok.hasMatch).join();
  }
}

class GcwTextInput extends StatelessWidget {
  const GcwTextInput({
    super.key,
    required this.controller,
    required this.label,
    required this.locale,
    required this.clipboard,
    this.inputType = GcwInputType.text,
    this.singleLine = false,
    this.monospace = false,
    this.helperText,
    this.errorText,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final String locale;

  /// App-Zwischenablage (Kern-Dienst, STATE-039) für „Zwischenablage…“.
  final ClipboardService clipboard;
  final GcwInputType inputType;
  final bool singleLine;
  final bool monospace;
  final String? helperText;
  final String? errorText;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final allowed = inputType.allowed;
    // Nur der Löschen-Knopf hängt am Text; `ListenableBuilder` baut ihn neu.
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextField(
        controller: controller,
        readOnly: readOnly,
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: singleLine && inputType == GcwInputType.text
            ? TextInputType.text
            : inputType.keyboard,
        // Mehrzeilig wächst von 3 bis 10 Zeilen, danach scrollt das Feld.
        minLines: singleLine ? 1 : 3,
        maxLines: singleLine ? 1 : 10,
        inputFormatters: [
          if (allowed != null)
            FilteringTextInputFormatter.allow(RegExp(allowed)),
        ],
        style: monospace ? monoStyle(context) : null,
        // UI-027: eigenes Kontextmenü = Plattform-Einträge + „Zwischenablage…“.
        contextMenuBuilder: (context, state) => gcwTextContextMenu(
          context,
          state,
          locale: locale,
          clipboard: clipboard,
          inputType: inputType,
        ),
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          // Einige Hinweise erklären auch Farben und Schreibweise.
          helperMaxLines: 5,
          errorText: errorText,
          suffixIcon: readOnly ? null : _actions(),
        ),
      ),
    );
  }

  Widget _actions() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (controller.text.isNotEmpty)
        IconButton(
          key: const ValueKey('gcw_clear'),
          tooltip: tr(locale, 'clear'),
          icon: const Icon(Icons.clear),
          onPressed: controller.clear,
        ),
      IconButton(
        key: const ValueKey('gcw_paste'),
        tooltip: tr(locale, 'paste'),
        icon: const Icon(Icons.content_paste),
        onPressed: () async {
          final data = await Clipboard.getData(Clipboard.kTextPlain);
          final text = data?.text ?? '';
          await clipboard.add(
            text,
          ); // Einfügen merkt sich den Wert (Maintainer)
          insertAtCursor(controller, inputType.filter(text));
        },
      ),
    ],
  );
}

/// Fügt [text] an der Cursorposition ein (bzw. ersetzt die Auswahl).
void insertAtCursor(TextEditingController controller, String text) {
  if (text.isEmpty) return;
  final selection = controller.selection.isValid
      ? controller.selection
      : TextSelection.collapsed(offset: controller.text.length);
  controller.value = controller.value.replaced(selection, text);
}

/// Löscht die Auswahl oder das Zeichen vor dem Cursor.
void deleteAtCursor(TextEditingController controller) {
  final text = controller.text;
  final selection = controller.selection.isValid
      ? controller.selection
      : TextSelection.collapsed(offset: text.length);
  if (!selection.isCollapsed) {
    controller.value = controller.value.replaced(selection, '');
    return;
  }
  final before = text.substring(0, selection.start).characters;
  if (before.isEmpty) return;
  controller.value = TextEditingValue(
    text: '${before.skipLast(1)}${text.substring(selection.start)}',
    selection: TextSelection.collapsed(
      offset: before.skipLast(1).string.length,
    ),
  );
}

/// Das eigene Kontextmenü (UI-027).
///
/// `state.contextMenuButtonItems` liefert die Einträge der Plattform fertig,
/// inklusive Verhalten (Ausschneiden, Kopieren, Einfügen, Alles auswählen).
/// Wir hängen nur „Zwischenablage…“ an. `AdaptiveTextSelectionToolbar`
/// zeichnet das Menü plattformtypisch (Android, iOS, Desktop/Web). Eigene
/// `selectionControls` wären der falsche Weg: Dann fehlen die
/// Plattform-Einträge oder sie verhalten sich anders.
Widget gcwTextContextMenu(
  BuildContext context,
  EditableTextState state, {
  required String locale,
  required ClipboardService clipboard,
  required GcwInputType inputType,
}) {
  final controller = state.widget.controller;
  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: state.contextMenuAnchors,
    buttonItems: [
      for (final item in state.contextMenuButtonItems)
        // „Einfügen“ der Plattform: Der Wert aus der Systemzwischenablage
        // landet zusätzlich in der App-Zwischenablage.
        if (item.type == ContextMenuButtonType.paste)
          ContextMenuButtonItem(
            type: item.type,
            label: item.label,
            onPressed: () {
              item.onPressed?.call();
              Clipboard.getData(Clipboard.kTextPlain).then((data) {
                return clipboard.add(data?.text ?? '');
              });
            },
          )
        else
          item,
      ContextMenuButtonItem(
        label: tr(locale, 'clipboard'),
        onPressed: () {
          ContextMenuController.removeAny(); // erst das Menü schließen
          showClipboardSheet(
            context,
            clipboard: clipboard,
            locale: locale,
            onPick: (text) =>
                insertAtCursor(controller, inputType.filter(text)),
          );
        },
      ),
    ],
  );
}

/// Sheet mit den letzten Einträgen der App-Zwischenablage (ui:`GcwClipboardSheet`).
Future<void> showClipboardSheet(
  BuildContext context, {
  required ClipboardService clipboard,
  required String locale,
  required ValueChanged<String> onPick,
}) async {
  final entries = await clipboard.load();
  if (!context.mounted) return;
  final openPage = AppScope.maybeOf(context)?.onOpenPage;
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          key: const ValueKey('gcw_clipboard_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(locale, 'clipboard.title'),
              style: Theme.of(sheet).textTheme.titleMedium,
            ),
            const SizedBox(height: GcwMetrics.space8),
            if (entries.isEmpty) Text(tr(locale, 'clipboard_empty')),
            // Die Zahl der Einträge ist nicht begrenzt (STATE-030): Die Liste
            // rollt und baut nur sichtbare Zeilen.
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: entries.length,
                itemBuilder: (_, i) => ListTile(
                  key: ValueKey('gcw_clipboard.${entries[i].id}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    entries[i].text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.input),
                  onTap: () {
                    onPick(entries[i].text);
                    Navigator.of(sheet).pop();
                  },
                ),
              ),
            ),
            if (openPage != null && entries.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('gcw_clipboard.edit'),
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    openPage(AppLocations.clipboard);
                  },
                  child: Text(tr(locale, 'clipboard.edit')),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
