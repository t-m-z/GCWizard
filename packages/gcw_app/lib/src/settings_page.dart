/// Einstellungen (Auszug): Sprache, Theme, Verlauf/Nutzung löschen.
///
/// Warum eine eigene Seite? Einstellungen sind eine App-Seite, kein Tool. Die
/// Werte liegen im `AppScope` (Sprache/Theme) bzw. in den Stores. Die vollständige
/// Gliederung steht in der UI-Spec (UIX-SCR-002); dieser Auszug zeigt das Muster.
library;

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'retention_settings.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onClearHistory,
    required this.onClearUsage,
    required this.coordinateFormat,
    required this.onCoordinateFormatChanged,
    required this.fontLevel,
    required this.onFontLevelChanged,
    required this.retention,
    required this.onRetentionChanged,
  });

  final Future<void> Function() onClearHistory;
  final Future<void> Function() onClearUsage;
  final String coordinateFormat;
  final void Function(String key) onCoordinateFormatChanged;
  final FontSizeLevel fontLevel;
  final void Function(FontSizeLevel value) onFontLevelChanged;
  final RetentionSettings retention;
  final Future<void> Function(RetentionSettings value) onRetentionChanged;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final locale = scope.locale;

    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, 'settings'))),
      body: ListView(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr(locale, 'settings.language')),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('EN')),
                    ButtonSegment(value: 'de', label: Text('DE')),
                  ],
                  selected: {locale},
                  onSelectionChanged: (values) =>
                      scope.onLocaleChanged(values.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.brightness_6),
              title: Text(tr(locale, 'settings.theme')),
              subtitle: Text(scope.themeMode.name),
              trailing: IconButton(
                onPressed: scope.onThemeToggled,
                icon: const Icon(Icons.contrast),
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.my_location),
              title: Text(tr(locale, 'settings.coordinate_format')),
              subtitle: DropdownButton<String>(
                isExpanded: true,
                value: coordinateFormat,
                items: [
                  for (final format in coordinateFormats)
                    DropdownMenuItem(
                      value: format.key,
                      child: Text(
                        tr(locale, format.titleKey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onCoordinateFormatChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          // Drei Schriftstufen wie in der UI-Spec (THM-33). Die Systemskala
          // multipliziert der Rahmen in `main.dart`; hier wird nur die Stufe
          // gewählt, damit die Änderung sofort sichtbar ist.
          Card(
            child: ListTile(
              leading: const Icon(Icons.format_size),
              title: Text(tr(locale, 'settings.text_scale')),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<FontSizeLevel>(
                  key: const ValueKey('settings.font_level'),
                  // Ohne Haken bleibt Platz für drei Wörter in 360 dp (kein Umbruch).
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: FontSizeLevel.small,
                      label: Text(tr(locale, 'font.small')),
                    ),
                    ButtonSegment(
                      value: FontSizeLevel.medium,
                      label: Text(tr(locale, 'font.medium')),
                    ),
                    ButtonSegment(
                      value: FontSizeLevel.large,
                      label: Text(tr(locale, 'font.large')),
                    ),
                  ],
                  selected: {fontLevel},
                  onSelectionChanged: (values) =>
                      onFontLevelChanged(values.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          // Aufräumen: je Bereich Tage und Anzahl, 0 = aus. Gespeichert und
          // angewendet wird erst beim Verlassen des Feldes oder mit „Fertig“,
          // damit „3“ auf dem Weg zu „30“ nicht kurz Daten löscht.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(GcwMetrics.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(locale, 'settings.cleanup'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    tr(locale, 'settings.cleanup_hint'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  _RetentionField(
                    fieldKey: const ValueKey('settings.history_days'),
                    label: tr(locale, 'settings.history_days'),
                    value: retention.historyDays,
                    onCommit: (v) =>
                        onRetentionChanged(retention.copyWith(historyDays: v)),
                  ),
                  _RetentionField(
                    fieldKey: const ValueKey('settings.history_entries'),
                    label: tr(locale, 'settings.history_entries'),
                    value: retention.historyEntries,
                    onCommit: (v) => onRetentionChanged(
                      retention.copyWith(historyEntries: v),
                    ),
                  ),
                  _RetentionField(
                    fieldKey: const ValueKey('settings.clipboard_days'),
                    label: tr(locale, 'settings.clipboard_days'),
                    value: retention.clipboardDays,
                    onCommit: (v) => onRetentionChanged(
                      retention.copyWith(clipboardDays: v),
                    ),
                  ),
                  _RetentionField(
                    fieldKey: const ValueKey('settings.clipboard_entries'),
                    label: tr(locale, 'settings.clipboard_entries'),
                    value: retention.clipboardEntries,
                    onCommit: (v) => onRetentionChanged(
                      retention.copyWith(clipboardEntries: v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: GcwMetrics.space8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(tr(locale, 'settings.clear_history')),
              onTap: () async {
                await onClearHistory();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr(locale, 'settings.cleared'))),
                  );
                }
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.insights_outlined),
              title: Text(tr(locale, 'settings.clear_usage')),
              onTap: () async {
                await onClearUsage();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr(locale, 'settings.cleared'))),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Zahlenfeld (nur Ziffern) mit Übernahme beim Verlassen oder „Fertig“.
/// Leer zählt als 0 (= aus). `GcwTextInput` passt hier nicht: Es hat keinen
/// Übernahme-Hook, und Einfügen/Löschen-Knöpfe brauchen Zahlenfelder nicht.
class _RetentionField extends StatefulWidget {
  const _RetentionField({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.onCommit,
  });

  final Key fieldKey;
  final String label;
  final int value;
  final void Function(int value) onCommit;

  @override
  State<_RetentionField> createState() => _RetentionFieldState();
}

class _RetentionFieldState extends State<_RetentionField> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.value}',
  );
  final FocusNode _focus = FocusNode();
  late int _committed = widget.value;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _commit() {
    final value = int.tryParse(_controller.text) ?? 0;
    _controller.text = '$value';
    if (value == _committed) return;
    _committed = value;
    widget.onCommit(value);
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: widget.fieldKey,
    controller: _controller,
    focusNode: _focus,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(labelText: widget.label),
    onSubmitted: (_) => _commit(),
  );
}
